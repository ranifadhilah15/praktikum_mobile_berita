
import 'dart:async';
import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';

typedef OpenArticle = Future<void> Function(
  BuildContext context,
  int id,
);

class ReaderPage extends StatefulWidget {
  final OpenArticle openArticle;
  final bool explore, saved;

  const ReaderPage({
    super.key,
    required this.openArticle,
    this.explore = false,
    this.saved = false,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late Future<List<List<Json>>> future;

  String search = '';
  int categoryId = 0;

  // TAHAP 3 - SORTING BERITA
  String sort = 'newest';

  Timer? debounce;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void didUpdateWidget(covariant ReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.saved != widget.saved) {
      debounce?.cancel();
      reload();
    }
  }

  void reload() {
    future = Future.wait([
      widget.saved
          ? api.list('bookmarks')
          : api.searchArticles(
              search,
              categoryId: categoryId,
              sort: sort,
            ),
      api.list('categories'),
    ]);
  }

  // TAHAP 1 - SEARCH BERITA
  void onSearch(String value) {
    search = value;

    debounce?.cancel();

    debounce = Timer(
      const Duration(milliseconds: 500),
      () {
        if (mounted) {
          setState(reload);
        }
      },
    );
  }

  // TAHAP 2 - FILTER KATEGORI
  void onCategoryChanged(int id) {
    debounce?.cancel();

    setState(() {
      categoryId = id;
      reload();
    });
  }

  // TAHAP 3 - SORTING BERITA
  void onSortChanged(String? value) {
    if (value == null) return;

    debounce?.cancel();

    setState(() {
      sort = value;
      reload();
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    debounce?.cancel();

    setState(reload);

    try {
      await future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<List<Json>>>(
        future: future,
        builder: (c, s) {
          final loading =
              s.connectionState != ConnectionState.done;

          final all = s.data?[0] ?? <Json>[];
          final cats = s.data?[1] ?? <Json>[];

          final categories = <Json>[
            {
              'id': 0,
              'name': 'Semua',
            },
            ...cats,
          ];

          final rows = all.where((a) {
            if (!widget.saved) {
              return true;
            }

            final categoryMatch =
                categoryId == 0 ||
                number(a['category_id']) == categoryId ||
                cats.any(
                  (cat) =>
                      number(cat['id']) == categoryId &&
                      str(cat['name']) == str(a['category']),
                );

            final searchMatch =
                ('${a['title']} ${a['content']}')
                    .toLowerCase()
                    .contains(search.toLowerCase());

            return categoryMatch && searchMatch;
          }).toList();

          // Sorting lokal untuk koleksi berita
          if (widget.saved) {
            rows.sort((a, b) {
              final dateA = str(a['created_at']);
              final dateB = str(b['created_at']);

              int result = dateA.compareTo(dateB);

              if (result == 0) {
                result = number(a['id'])
                    .compareTo(number(b['id']));
              }

              return sort == 'oldest'
                  ? result
                  : -result;
            });
          }

          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                18, 8, 18, 30,
              ),
              children: [
                Text(
                  widget.saved
                      ? 'Koleksi Anda'
                      : widget.explore
                          ? 'Eksplorasi berita'
                          : 'Wawasan hari ini',
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                    color: ink,
                  ),
                ),

                Text(
                  widget.saved
                      ? 'Baca kembali berita pilihan Anda.'
                      : 'Temukan perspektif baru setiap hari.',
                ),

                const SizedBox(height: 18),

                // Search Berita
                TextField(
                  onChanged: onSearch,
                  decoration: const InputDecoration(
                    hintText: 'Cari berita...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),

                const SizedBox(height: 12),

                // Filter Kategori
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: categories.map((cat) {
                      final id = number(cat['id']);
                      final name = str(cat['name']);

                      return Padding(
                        padding: const EdgeInsets.only(
                          right: 8,
                        ),
                        child: ChoiceChip(
                          label: Text(name),
                          selected: categoryId == id,
                          onSelected: (_) {
                            onCategoryChanged(id);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                // TAHAP 3 - PILIHAN SORTING
                Row(
                  children: [
                    const Icon(
                      Icons.sort,
                      color: blue,
                    ),

                    const SizedBox(width: 8),

                    const Text(
                      'Urutkan:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: DropdownButton<String>(
                        value: sort,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'newest',
                            child: Text('Terbaru'),
                          ),
                          DropdownMenuItem(
                            value: 'oldest',
                            child: Text('Terlama'),
                          ),
                        ],
                        onChanged: onSortChanged,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )

                else if (s.hasError)
                  LoadError(
                    s.error!,
                    () => setState(reload),
                  )

                else ...[
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(30),
                      child: Center(
                        child: Text(
                          search.trim().isNotEmpty
                              ? 'Berita tidak ditemukan.'
                              : categoryId != 0
                                  ? 'Tidak ada berita pada kategori ini.'
                                  : 'Tidak ada berita.',
                        ),
                      ),
                    ),

                  if (rows.isNotEmpty &&
                      !widget.explore &&
                      !widget.saved) ...[
                    const Text(
                      'TOP STORY',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: blue,
                      ),
                    ),

                    NewsCard(
                      rows.first,
                      () => open(rows.first),
                      featured: true,
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Berita lainnya',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],

                  ...rows
                      .skip(
                        rows.isNotEmpty &&
                                !widget.explore &&
                                !widget.saved
                            ? 1
                            : 0,
                      )
                      .map(
                        (a) => NewsCard(
                          a,
                          () => open(a),
                        ),
                      ),
                ],
              ],
            ),
          );
        },
      );

  Future<void> open(Json a) async {
    await widget.openArticle(
      context,
      number(a['id']),
    );

    if (mounted) {
      await refresh();
    }
  }
}

class BasicDetail extends StatefulWidget {
  final int id;

  const BasicDetail(this.id, {super.key});

  @override
  State<BasicDetail> createState() => _BasicDetailState();
}

class _BasicDetailState extends State<BasicDetail> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = Future.wait([
      api.detail(widget.id),
      api.list('comments', id: widget.id),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Detail berita'),
        ),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (s.hasError) {
              return LoadError(
                s.error!,
                () => setState(reload),
              );
            }

            final a = s.data![0] as Json;
            final comments = s.data![1] as List<Json>;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ArticleBody(a),
                const Divider(),
                Text(
                  'Komentar (${comments.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                if (comments.isEmpty)
                  const Text('Belum ada komentar.'),
                ...comments.map(
                  (m) => ListTile(
                    title: Text(str(m['name'])),
                    subtitle: Text(str(m['comment'])),
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
}

class ArticleBody extends StatelessWidget {
  final Json a;

  const ArticleBody(this.a, {super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            str(a['category']).toUpperCase(),
            style: const TextStyle(
              color: blue,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            str(a['title']),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: ink,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 14),
          Text('${a['author']} • ${a['created_at']}'),
          const SizedBox(height: 18),
          NewsImage(
            str(a['image_url']),
            height: 240,
          ),
          const SizedBox(height: 20),
          Text(
            str(a['content']),
            style: const TextStyle(
              fontSize: 17,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 22),
        ],
      );
}
