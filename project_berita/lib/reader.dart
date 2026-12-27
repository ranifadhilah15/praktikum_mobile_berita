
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

  final searchController = TextEditingController();
  final scrollController = ScrollController();

  String search = '';
  int categoryId = 0;
  String sort = 'newest';

  int page = 1;
  int totalPages = 0;
  int total = 0;
  final int limit = 2;

  bool loading = true;
  Object? error;

  Timer? debounce;
  int requestId = 0;

  ColorScheme get colors => Theme.of(context).colorScheme;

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

  // ==========================================
  // MENGAMBIL DATA DARI API
  // ==========================================

  Future<void> loadNews() async {
    final currentRequest = ++requestId;

    final keyword = search.trim();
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

          final searchMatch = str(a['title'])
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

  // ==========================================
  // PENCARIAN BERITA
  // ==========================================

  void onSearch(String value) {
    debounce?.cancel();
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
        if (mounted) loadNews();
      },
    );
  }

  // ==========================================
  // FILTER KATEGORI
  // ==========================================

  void onCategoryChanged(int id) {
    debounce?.cancel();

    setState(() {
      categoryId = id;
      page = 1;
    });

    loadNews();
  }

  // ==========================================
  // SORTING BERITA
  // ==========================================

  void onSortChanged(String? value) {
    if (value == null) return;

    debounce?.cancel();

    setState(() {
      sort = value;
      page = 1;
    });

    loadNews();
  }

  // ==========================================
  // PAGINATION
  // ==========================================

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

    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

  void clearSearch() {
    debounce?.cancel();
    searchController.clear();

    setState(() {
      search = '';
      page = 1;
    });

    loadNews();
  }

  void resetFilter() {
    debounce?.cancel();
    searchController.clear();

    setState(() {
      search = '';
      categoryId = 0;
      sort = 'newest';
      page = 1;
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
    searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  // ==========================================
  // HEADER MODERN
  // ==========================================

  Widget buildHeader() {
    return ReaderHeroBanner(
      explore: widget.explore,
      saved: widget.saved,
      memberName: str(api.user?['name']).trim(),
    );
  }

  // ==========================================
  // SEARCH BAR
  // ==========================================

  Widget buildSearch() {
    return TextField(
      controller: searchController,
      onChanged: onSearch,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        hintText: 'Cari judul berita menarik...',
        hintStyle: TextStyle(
          color: colors.onSurfaceVariant,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: colors.primary,
          size: 26,
        ),
        suffixIcon: search.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: clearSearch,
                icon: Icon(
                  Icons.close_rounded,
                  color: colors.onSurfaceVariant,
                ),
              )
            : null,
        filled: true,
        fillColor: colors.surface,
      ),
    );
  }

  // ==========================================
  // GRID SELURUH KATEGORI BERITA
  // ==========================================

  Widget buildCategories() {
    final categories = <Json>[
      {'id': 0, 'name': 'Semua'},
      ...cats,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jelajahi Kategori',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Temukan berita sesuai minat kamu.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 18),

        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final columns = width >= 1000
                ? 7
                : width >= 750
                    ? 4
                    : width >= 340
                        ? 3
                        : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 150,
              ),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final id = number(cat['id']);
                final name = str(cat['name']);
                final iconKey = str(cat['icon']);
                final selected = categoryId == id;
                final accent = categoryColor(name, iconKey);

                return Material(
                  color: selected
                      ? colors.primaryContainer
                      : colors.surface,
                  borderRadius:
                      BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(20),
                    onTap: () => onCategoryChanged(id),
                    child: AnimatedContainer(
                      duration: const Duration(
                        milliseconds: 200,
                      ),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? colors.primary
                              : colors.outlineVariant,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  accent,
                                  Color.lerp(
                                    accent,
                                    Colors.white,
                                    0.18,
                                  )!,
                                ],
                              ),
                              borderRadius:
                                  BorderRadius.circular(15),
                            ),
                            child: Icon(
                              categoryIcon(name, iconKey),
                              color: Colors.white,
                              size: 25,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Flexible(
                            child: Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow:
                                  TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),

                          const SizedBox(height: 5),

                          if (selected)
                            Icon(
                              Icons.check_circle_rounded,
                              color: colors.primary,
                              size: 17,
                            )
                          else
                            const SizedBox(height: 17),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  // ==========================================
  // SORTING DAN RESET FILTER
  // ==========================================

  Widget buildSorting() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.sort_rounded,
                color: colors.primary,
              ),

              const SizedBox(width: 8),

              Text(
                'Urutkan:',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(width: 10),

              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: sort,
                  dropdownColor: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  iconEnabledColor: colors.primary,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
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

          TextButton.icon(
            onPressed: resetFilter,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 19,
            ),
            label: const Text('Reset Filter'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // JUDUL DAFTAR BERITA
  // ==========================================

  String get selectedCategoryName {
    for (final cat in cats) {
      if (number(cat['id']) == categoryId) {
        return str(cat['name']);
      }
    }

    return 'Semua';
  }

  Widget buildSectionTitle() {
    return Row(
      children: [
        Container(
          width: 5,
          height: 30,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            search.trim().isNotEmpty
                ? 'Hasil Pencarian'
                : categoryId != 0
                    ? selectedCategoryName
                    : widget.saved
                        ? 'Berita Tersimpan'
                        : sort == 'oldest'
                            ? 'Berita Terlama'
                            : 'Berita Terbaru',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
              letterSpacing: -0.5,
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            '$total berita',
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // LOADING INDICATOR
  // ==========================================

  Widget buildLoading() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          CircularProgressIndicator(
            color: colors.primary,
            strokeWidth: 3,
          ),

          const SizedBox(height: 20),

          Text(
            'Sedang memuat berita...',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.saved
                  ? Icons.bookmark_border_rounded
                  : Icons.search_off_rounded,
              color: colors.primary,
              size: 45,
            ),
          ),

          const SizedBox(height: 22),

          Text(
            'Berita Tidak Ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            search.trim().isNotEmpty
                ? 'Tidak ada berita dengan kata kunci '
                  '"$search". Coba kata kunci lainnya.'
                : categoryId != 0
                    ? 'Belum ada berita pada kategori '
                      '$selectedCategoryName.'
                    : widget.saved
                        ? 'Belum ada berita dalam koleksi Anda.'
                        : 'Belum ada berita yang tersedia.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: resetFilter,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reset Filter'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CARD BERITA MODERN
  // ==========================================

  Widget buildArticleCard(Json a, {bool featured = false}) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: dark ? 0 : 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      color: colors.surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: () => open(a),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  NewsImage(
                    str(a['image_url']),
                    height: kNewsCardImageHeight,
                  ),
                  if (featured)
                    Positioned(
                      top: 13,
                      left: 13,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              color: Colors.white,
                              size: 17,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'TOP STORY',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              CategoryBadge(
                str(a['category']),
                iconKey: str(a['category_icon']),
              ),

              const SizedBox(height: 12),

              Text(
                str(a['title']),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                  letterSpacing: -0.4,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                str(a['content']),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  UserAvatar(
                    name: str(a['author']),
                    avatarUrl: str(a['author_avatar']),
                    size: 36,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          str(a['author']),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          formatIndonesianDate(a['created_at']),
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              const Divider(),

              const SizedBox(height: 5),

              Wrap(
                spacing: 15,
                runSpacing: 10,
                crossAxisAlignment:
                    WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.thumb_up_alt_outlined,
                        color: colors.primary,
                        size: 18,
                      ),

                      const SizedBox(width: 5),

                      Text(
                        '${number(a['likes'])}',
                        style: TextStyle(
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: colors.primary,
                        size: 18,
                      ),

                      const SizedBox(width: 5),

                      Text(
                        '${number(a['comment_count'])}',
                        style: TextStyle(
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),

                  TextButton.icon(
                    onPressed: () => open(a),
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                    ),
                    label: const Text('Baca Berita'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // LAYOUT BERITA RESPONSIF
  // ==========================================

  Widget buildNewsList() {
    final featured =
        rows.isNotEmpty &&
        !widget.saved &&
        !widget.explore &&
        search.trim().isEmpty &&
        categoryId == 0 &&
        sort == 'newest' &&
        page == 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 750;
        final columns = wide ? 2 : 1;
        const spacing = 16.0;

        final cardWidth =
            (constraints.maxWidth -
                    spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: rows.asMap().entries.map((entry) {
            return SizedBox(
              width: cardWidth,
              child: buildArticleCard(
                entry.value,
                featured: featured && entry.key == 0,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // ==========================================
  // PAGINATION MODERN
  // ==========================================

  Widget buildPagination() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Menampilkan '
            '${(page - 1) * limit + 1}–'
            '${(page - 1) * limit + rows.length} '
            'dari $total berita',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment:
                WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: page > 1
                    ? () => changePage(page - 1)
                    : null,
                icon: const Icon(
                  Icons.chevron_left_rounded,
                ),
                label: const Text('Sebelumnya'),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$page / $totalPages',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              FilledButton.icon(
                onPressed: page < totalPages
                    ? () => changePage(page + 1)
                    : null,
                icon: const Icon(
                  Icons.chevron_right_rounded,
                ),
                label: const Text('Berikutnya'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FOOTER
  // ==========================================

  Widget buildFooter() {
    return Column(
      children: [
        const Divider(),

        const SizedBox(height: 22),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.newspaper_rounded,
                color: colors.primary,
                size: 22,
              ),
            ),

            const SizedBox(width: 9),

            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'News',
                    style: TextStyle(
                      color: colors.onSurface,
                    ),
                  ),
                  TextSpan(
                    text: 'Hub.',
                    style: TextStyle(
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Text(
          'Explore. Read. Discover.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Flutter • REST API • MySQL',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          '© 2026 NewsHub',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAMPILAN UTAMA READER
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: colors.primary,
      onRefresh: refresh,
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          18, 18, 18, 30,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1150,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  buildHeader(),

                  const SizedBox(height: 24),

                  buildSearch(),

                  const SizedBox(height: 28),

                  buildCategories(),

                  const SizedBox(height: 24),

                  buildSorting(),

                  const SizedBox(height: 28),

                  if (loading)
                    buildLoading()

                  else if (error != null)
                    LoadError(
                      error!,
                      () {
                        loadNews();
                      },
                    )

                  else ...[
                    buildSectionTitle(),

                    const SizedBox(height: 18),

                    if (rows.isEmpty)
                      buildEmpty()
                    else
                      buildNewsList(),

                    if (totalPages > 0) ...[
                      const SizedBox(height: 24),
                      buildPagination(),
                    ],
                  ],

                  const SizedBox(height: 30),

                  buildFooter(),
                ],
              ),
            ),
          ),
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

class ReaderHeroBanner extends StatelessWidget {
  final bool explore;
  final bool saved;
  final String memberName;

  const ReaderHeroBanner({
    super.key,
    this.explore = false,
    this.saved = false,
    this.memberName = '',
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;
    final showGreeting =
        !explore && !saved && memberName.isNotEmpty;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? const [
                  Color(0xFF172554),
                  Color(0xFF1E40AF),
                ]
              : const [
                  Color(0xFF1E3A8A),
                  Color(0xFF2563EB),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -45,
            top: -65,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            right: 65,
            bottom: -85,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(26),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 650;

                return Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(30),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'YOUR DAILY NEWS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    letterSpacing: 1,
                                    fontWeight:
                                        FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (showGreeting) ...[
                            const SizedBox(height: 18),

                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withValues(alpha: 0.16),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.waving_hand_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Halo, $memberName!',
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: wide ? 20 : 17,
                                          fontWeight:
                                              FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      const Text(
                                        'Selamat datang kembali di NewsHub.',
                                        style: TextStyle(
                                          color: Color(0xFFDBEAFE),
                                          fontSize: 12,
                                          fontWeight:
                                              FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],

                          SizedBox(height: showGreeting ? 16 : 20),

                          Text(
                            saved
                                ? 'Koleksi Berita Anda.'
                                : explore
                                    ? 'Eksplorasi Dunia.'
                                    : 'Satu Tempat,\nSejuta Wawasan.',
                            style: TextStyle(
                              fontSize: wide ? 42 : 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                              letterSpacing: -1,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            saved
                                ? 'Baca kembali berita favorit Anda.'
                                : 'Temukan informasi terkini dan '
                                  'berbagai cerita menarik dari '
                                  'kategori pilihanmu.',
                            style: const TextStyle(
                              color: Color(0xFFEFF6FF),
                              fontSize: 15,
                              height: 1.6,
                            ),
                          ),

                          const SizedBox(height: 22),

                          const Wrap(
                            spacing: 8,
                            crossAxisAlignment:
                                WrapCrossAlignment.center,
                            children: [
                              Icon(
                                Icons.public_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                              Text(
                                'Stay informed. Stay inspired.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (wide) ...[
                      const SizedBox(width: 25),

                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(35),
                          border: Border.all(
                            color: Colors.white
                                .withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.newspaper_rounded,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN DETAIL BERITA
// ==========================================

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
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Berita',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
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
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 850,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius:
                          BorderRadius.circular(24),
                      border: Border.all(
                        color: colors.outlineVariant,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        ArticleBody(a),

                        const Divider(),

                        const SizedBox(height: 15),

                        Text(
                          'Komentar (${comments.length})',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),

                        const SizedBox(height: 16),

                        if (comments.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .scaffoldBackgroundColor,
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline,
                                  color: colors.primary,
                                  size: 35,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  'Belum ada komentar.',
                                  style: TextStyle(
                                    color:
                                        colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        ...comments.map(
                          (m) => Container(
                            margin: const EdgeInsets.only(
                              bottom: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .scaffoldBackgroundColor,
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              title: Text(
                                str(m['name']),
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    str(m['comment']),
                                    style: TextStyle(
                                      color: colors
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisSize:
                                        MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons
                                            .thumb_up_alt_outlined,
                                        size: 15,
                                        color:
                                            colors.primary,
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        '${number(m['like_count'])}',
                                        style: TextStyle(
                                          color: colors
                                              .onSurfaceVariant,
                                          fontSize: 12,
                                          fontWeight:
                                              FontWeight
                                                  .w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              leading: CircleAvatar(
                                backgroundColor:
                                    colors.primaryContainer,
                                child: Icon(
                                  Icons.person_outline,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==========================================
// ISI ARTIKEL
// ==========================================

class ArticleBody extends StatelessWidget {
  final Json a;

  const ArticleBody(this.a, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryBadge(
          str(a['category']),
          iconKey: str(a['category_icon']),
        ),

        const SizedBox(height: 18),

        Text(
          str(a['title']),
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1.2,
            letterSpacing: -0.7,
          ),
        ),

        const SizedBox(height: 20),

        Row(
          children: [
            UserAvatar(
              name: str(a['author']),
              avatarUrl: str(a['author_avatar']),
              size: 46,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    str(a['author']),
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    formatIndonesianDate(
                      a['created_at'],
                      withTime: true,
                    ),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        ArticleImageSlider(
          images: parseArticleImages(a),
          height: 280,
        ),

        const SizedBox(height: 24),

        Text(
          str(a['content']),
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 17,
            height: 1.9,
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}
