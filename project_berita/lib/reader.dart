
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
  List<Json> rows = [];
  List<Json> cats = [];

  String search = '';
  int categoryId = 0;
  String sort = 'newest';

  // TAHAP 4 - PAGINATION
  int page = 1;
  int totalPages = 0;
  int total = 0;
  final int limit = 2;

  bool loading = true;
  Object? error;

  Timer? debounce;
  int requestId = 0;

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  @override
  void didUpdateWidget(covariant ReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.saved != widget.saved) {
      debounce?.cancel();
      page = 1;
      loadNews();
    }
  }

  // Mengambil berita dari API
  Future<void> loadNews() async {
    final currentRequest = ++requestId;

    final keyword = search;
    final selectedCategory = categoryId;
    final selectedSort = sort;
    final requestedPage = page;
    final saved = widget.saved;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final categories = await api.list('categories');

      if (!mounted || currentRequest != requestId) {
        return;
      }

      List<Json> articles = [];
      int resultTotal = 0;
      int resultPages = 0;
      int resultPage = requestedPage;

      if (saved) {
        // Pagination lokal untuk koleksi berita
        final bookmarks = await api.list('bookmarks');

        final filtered = bookmarks.where((a) {
          final categoryMatch =
              selectedCategory == 0 ||
              number(a['category_id']) == selectedCategory ||
              categories.any(
                (cat) =>
                    number(cat['id']) == selectedCategory &&
                    str(cat['name']) == str(a['category']),
              );

          final searchMatch =
              ('${a['title']} ${a['content']}')
                  .toLowerCase()
                  .contains(keyword.toLowerCase());

          return categoryMatch && searchMatch;
        }).toList();

        filtered.sort((a, b) {
          int result = str(a['created_at'])
              .compareTo(str(b['created_at']));

          if (result == 0) {
            result = number(a['id'])
                .compareTo(number(b['id']));
          }

          return selectedSort == 'oldest'
              ? result
              : -result;
        });

        resultTotal = filtered.length;
        resultPages = (resultTotal / limit).ceil();

        if (resultPages == 0) {
          resultPage = 1;
        } else if (resultPage > resultPages) {
          resultPage = resultPages;
        }

        articles = filtered
            .skip((resultPage - 1) * limit)
            .take(limit)
            .toList();

      } else {
        // Pagination melalui PHP API dan MySQL
        final result = await api.getArticles(
          search: keyword,
          categoryId: selectedCategory,
          sort: selectedSort,
          page: requestedPage,
          limit: limit,
        );

        articles = (result['data'] as List)
            .map(
              (e) => Map<String, dynamic>.from(e as Map),
            )
            .toList();

        final pagination = Map<String, dynamic>.from(
          result['pagination'] as Map,
        );

        resultTotal = number(pagination['total']);
        resultPages = number(pagination['total_pages']);
        resultPage = number(pagination['page']);
      }

      if (!mounted || currentRequest != requestId) {
        return;
      }

      setState(() {
        cats = categories;
        rows = articles;
        total = resultTotal;
        totalPages = resultPages;
        page = resultPage;
        loading = false;
      });

    } catch (e) {
      if (!mounted || currentRequest != requestId) {
        return;
      }

      setState(() {
        error = e;
        loading = false;
      });
    }
  }

  // TAHAP 1 - SEARCH
  void onSearch(String value) {
    debounce?.cancel();

    // Membatalkan hasil permintaan lama
    requestId++;

    setState(() {
      search = value;
      page = 1;
      loading = true;
      error = null;
    });

    debounce = Timer(
      const Duration(milliseconds: 500),
      () {
        if (mounted) {
          loadNews();
        }
      },
    );
  }

  // TAHAP 2 - FILTER KATEGORI
  void onCategoryChanged(int id) {
    debounce?.cancel();

    setState(() {
      categoryId = id;
      page = 1;
    });

    loadNews();
  }

  // TAHAP 3 - SORTING
  void onSortChanged(String? value) {
    if (value == null) return;

    debounce?.cancel();

    setState(() {
      sort = value;
      page = 1;
    });

    loadNews();
  }

  // TAHAP 4 - PINDAH HALAMAN
  void changePage(int newPage) {
    if (loading ||
        newPage < 1 ||
        newPage > totalPages) {
      return;
    }

    setState(() {
      page = newPage;
    });

    loadNews();
  }

  Future<void> refresh() async {
    debounce?.cancel();
    await loadNews();
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = <Json>[
      {
        'id': 0,
        'name': 'Semua',
      },
      ...cats,
    ];

    final featured =
        rows.isNotEmpty &&
        !widget.explore &&
        !widget.saved &&
        page == 1;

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

          // Search berita
          TextField(
            onChanged: onSearch,
            decoration: const InputDecoration(
              hintText: 'Cari berita...',
              prefixIcon: Icon(Icons.search),
            ),
          ),

          const SizedBox(height: 12),

          // Filter kategori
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

          // Sorting berita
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

          else if (error != null)
            LoadError(
              error!,
              () {
                loadNews();
              },
            )

          else ...[
            // Informasi jumlah berita
            Text(
              'Total $total berita',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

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

            if (featured) ...[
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

              if (rows.length > 1) ...[
                const SizedBox(height: 18),

                const Text(
                  'Berita lainnya',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],

            ...rows
                .skip(featured ? 1 : 0)
                .map(
                  (a) => NewsCard(
                    a,
                    () => open(a),
                  ),
                ),

            // TAHAP 4 - TOMBOL PAGINATION
            if (totalPages > 0) ...[
              const SizedBox(height: 24),

              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: page > 1
                        ? () => changePage(page - 1)
                        : null,
                    icon: const Icon(
                      Icons.chevron_left,
                    ),
                    label: const Text('Sebelumnya'),
                  ),

                  Text(
                    'Halaman $page dari $totalPages',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  OutlinedButton.icon(
                    onPressed: page < totalPages
                        ? () => changePage(page + 1)
                        : null,
                    icon: const Icon(
                      Icons.chevron_right,
                    ),
                    label: const Text('Berikutnya'),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ],
        ],
      ),
    );
  }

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
