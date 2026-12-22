import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';

// ==========================================
// HALAMAN RIWAYAT BACA
// ==========================================

class HistoryPage extends StatefulWidget {
  final Api api;
  final int userId;
  final Future<void> Function(BuildContext, int) openArticle;

  const HistoryPage({
    super.key,
    required this.api,
    required this.userId,
    required this.openArticle,
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<Json>> future;
  bool busy = false;

  ColorScheme get colors => Theme.of(context).colorScheme;

  bool get isLoggedIn => widget.userId > 0 && widget.api.token != null;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = isLoggedIn
        ? widget.api.getHistory(widget.userId)
        : Future.value(<Json>[]);
  }

  Future<void> refresh() async {
    setState(reload);
    try {
      await future;
    } catch (_) {}
  }

  Future<void> clearAll() async {
    if (busy || !isLoggedIn) return;

    final approved = await confirm(
      context,
      'Hapus Riwayat Baca?',
      'Semua riwayat berita yang pernah Anda baca akan dihapus.',
    );

    if (!approved || !mounted) return;

    setState(() => busy = true);

    try {
      await widget.api.clearHistory(widget.userId);
      if (!mounted) return;
      notice(context, 'Riwayat baca berhasil dihapus.');
      setState(reload);
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget buildGuestState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.history_rounded,
                    size: 38,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Masuk untuk Melihat Riwayat',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Silakan login terlebih dahulu agar berita yang Anda baca tersimpan otomatis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Container(
              margin: const EdgeInsets.only(top: 40),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 46,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Ada Riwayat Baca',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Berita yang Anda buka akan tampil di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildHistoryCard(Json h) {
    final articleId = number(h['article_id']);
    final image = str(h['image']);
    final category = str(h['category_name']);

    return Card(
      elevation: 0,
      color: colors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await widget.openArticle(context, articleId);
          if (mounted) await refresh();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 82,
                  height: 82,
                  child: NewsImage(image, height: 82),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (category.isNotEmpty) ...[
                      Text(
                        category,
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      str(h['title']),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dibaca: ${formatIndonesianDate(h['read_at'], withTime: true)}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Baca',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (isLoggedIn)
            IconButton(
              tooltip: 'Hapus Semua Riwayat',
              onPressed: busy ? null : clearAll,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: !isLoggedIn
          ? buildGuestState()
          : FutureBuilder<List<Json>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return LoadError(snapshot.error!, () => setState(reload));
                }

                final items = snapshot.data ?? <Json>[];

                if (items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refresh,
                    child: buildEmptyState(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (busy) ...[
                                const LinearProgressIndicator(),
                                const SizedBox(height: 12),
                              ],
                              ...items.map(buildHistoryCard),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
