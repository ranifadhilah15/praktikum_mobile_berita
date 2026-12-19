
import 'package:flutter/material.dart';
import 'api.dart';

class NewsStatisticsPage extends StatefulWidget {
  const NewsStatisticsPage({super.key});

  @override
  State<NewsStatisticsPage> createState() =>
      _NewsStatisticsPageState();
}

class _NewsStatisticsPageState
    extends State<NewsStatisticsPage> {
  late Future<Json> future;

  String search = '';

  ColorScheme get colors =>
      Theme.of(context).colorScheme;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = api.request('GET', 'article_stats');
  }

  Future<void> refresh() async {
    setState(reload);

    try {
      await future;
    } catch (_) {}
  }

  List<Json> getRows(dynamic value) {
    return (value as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // ==========================================
  // HEADER STATISTIK
  // ==========================================

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172554),
            Color(0xFF2563EB),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.analytics_outlined,
            color: Colors.white,
            size: 36,
          ),
          SizedBox(height: 16),
          Text(
            'Statistik Berita',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Pantau performa berita dan aktivitas '
            'pembaca NewsHub.',
            style: TextStyle(
              color: Color(0xFFDBEAFE),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU STATISTIK
  // ==========================================

  Widget statCard(
    String label,
    int value,
    IconData icon,
    Color accent,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(height: 14),
          Text(
            '$value',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSummary(Json data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= 750 ? 3 : 2;

        final width =
            (constraints.maxWidth -
                    ((columns - 1) * 12)) /
                columns;

        final cards = [
          statCard(
            'Total Berita',
            number(data['total_articles']),
            Icons.article_outlined,
            Colors.blue,
          ),
          statCard(
            'Total Tayangan',
            number(data['total_views']),
            Icons.visibility_outlined,
            Colors.indigo,
          ),
          statCard(
            'Total Like',
            number(data['total_likes']),
            Icons.thumb_up_outlined,
            Colors.green,
          ),
          statCard(
            'Total Dislike',
            number(data['total_dislikes']),
            Icons.thumb_down_outlined,
            Colors.red,
          ),
          statCard(
            'Total Komentar',
            number(data['total_comments']),
            Icons.chat_bubble_outline,
            Colors.orange,
          ),
          statCard(
            'Total Bookmark',
            number(data['total_bookmarks']),
            Icons.bookmark_outline,
            Colors.teal,
          ),
        ];

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards
              .map(
                (card) => SizedBox(
                  width: width,
                  child: card,
                ),
              )
              .toList(),
        );
      },
    );
  }

  // ==========================================
  // JUDUL BAGIAN
  // ==========================================

  Widget sectionTitle(
    String title,
    String description,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: TextStyle(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget panel(Widget child) {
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
      child: child,
    );
  }

  Widget emptyData(String message) {
    return panel(
      Column(
        children: [
          Icon(
            Icons.bar_chart_rounded,
            size: 44,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GRAFIK BERDASARKAN KATEGORI
  // ==========================================

  Widget buildCategoryChart(
    List<Json> categories,
    int total,
  ) {
    if (categories.isEmpty) {
      return emptyData('Belum ada kategori berita.');
    }

    return panel(
      Column(
        children: categories.map((row) {
          final count = number(row['total_articles']);
          final views = number(row['total_views']);

          final progress =
              total == 0 ? 0.0 : count / total;

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        str(row['name']),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text('$count berita'),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress
                        .clamp(0.0, 1.0)
                        .toDouble(),
                    minHeight: 12,
                    backgroundColor:
                        colors.surfaceContainerHighest,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '$views tayangan • '
                  '${(progress * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // INFORMASI INTERAKSI BERITA
  // ==========================================

  Widget metric(
    IconData icon,
    int value,
    String label,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: colors.primary,
        ),
        const SizedBox(width: 5),
        Text(
          '$value $label',
          style: TextStyle(
            fontSize: 12,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // KARTU BERITA
  // ==========================================

  Widget articleCard(
    Json row, {
    int? rank,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rank != null) ...[
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              foregroundColor:
                  colors.onPrimaryContainer,
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  str(row['category']),
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  str(row['title']),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 15,
                  runSpacing: 10,
                  children: [
                    metric(
                      Icons.visibility_outlined,
                      number(row['views']),
                      'tayangan',
                    ),
                    metric(
                      Icons.thumb_up_outlined,
                      number(row['likes']),
                      'like',
                    ),
                    metric(
                      Icons.thumb_down_outlined,
                      number(row['dislikes']),
                      'dislike',
                    ),
                    metric(
                      Icons.chat_bubble_outline,
                      number(row['comments']),
                      'komentar',
                    ),
                    metric(
                      Icons.bookmark_outline,
                      number(row['bookmarks']),
                      'disimpan',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Json>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState !=
            ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = Map<String, dynamic>.from(
          snapshot.data!['data'] as Map,
        );

        final categories =
            getRows(data['category_stats']);

        final popular =
            getRows(data['popular_articles']);

        final articles =
            getRows(data['article_details']);

        final filtered = articles.where((row) {
          final keyword = search.toLowerCase();

          return str(row['title'])
                  .toLowerCase()
                  .contains(keyword) ||
              str(row['category'])
                  .toLowerCase()
                  .contains(keyword);
        }).toList();

        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1000,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      buildHeader(),

                      const SizedBox(height: 18),

                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text(
                            'Perbarui Statistik',
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      sectionTitle(
                        'Ringkasan Statistik',
                        'Jumlah aktivitas seluruh berita.',
                      ),

                      buildSummary(data),

                      const SizedBox(height: 30),

                      sectionTitle(
                        'Statistik Kategori',
                        'Distribusi jumlah berita '
                        'berdasarkan kategori.',
                      ),

                      buildCategoryChart(
                        categories,
                        number(data['total_articles']),
                      ),

                      const SizedBox(height: 30),

                      sectionTitle(
                        '5 Berita Terpopuler',
                        'Berita dengan jumlah tayangan '
                        'terbanyak.',
                      ),

                      if (popular.isEmpty)
                        emptyData(
                          'Belum ada berita yang ditayangkan.',
                        ),

                      for (int i = 0;
                          i < popular.length;
                          i++)
                        articleCard(
                          popular[i],
                          rank: i + 1,
                        ),

                      const SizedBox(height: 30),

                      sectionTitle(
                        'Statistik Seluruh Berita',
                        'Lihat performa setiap artikel.',
                      ),

                      TextField(
                        onChanged: (value) {
                          setState(() => search = value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari judul atau kategori...',
                          prefixIcon:
                              const Icon(Icons.search),
                          filled: true,
                          fillColor: colors.surface,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      if (filtered.isEmpty)
                        emptyData(
                          'Tidak ada berita ditemukan.',
                        ),

                      for (final row in filtered)
                        articleCard(row),

                      const SizedBox(height: 24),

                      Center(
                        child: Text(
                          '© 2026 NewsHub • Statistik Admin',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
