import 'package:flutter/material.dart';
import 'api.dart';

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
  List<Json> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (widget.userId <= 0) {
      setState(() => loading = false);
      return;
    }
    setState(() => loading = true);
    try {
      final data = await widget.api.getHistory(widget.userId);
      if (mounted) {
        setState(() {
          items = data;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Riwayat?'),
        content: const Text(
          'Semua riwayat berita yang pernah Anda baca akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await widget.api.clearHistory(widget.userId);
    if (mounted) {
      setState(() => items = []);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Riwayat baca berhasil dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Baca',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (widget.userId > 0 && items.isNotEmpty)
            IconButton(
              tooltip: 'Hapus Semua Riwayat',
              onPressed: clearAll,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: widget.userId <= 0
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada riwayat baca.\nSilakan login terlebih dahulu untuk menyimpan riwayat berita Anda.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : loading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(
                      child: Text('Belum ada berita yang dibaca.'),
                    )
                  : RefreshIndicator(
                      onRefresh: load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final h = items[i];
                          final articleId = number(h['article_id']);
                          final image = str(h['image']);
                          final category = str(h['category_name']);

                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: colors.outlineVariant),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: image.isNotEmpty
                                    ? Image.network(
                                        image,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 64,
                                          height: 64,
                                          color: colors.primaryContainer,
                                          child: Icon(
                                            Icons.newspaper_rounded,
                                            color: colors.primary,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        width: 64,
                                        height: 64,
                                        color: colors.primaryContainer,
                                        child: Icon(
                                          Icons.newspaper_rounded,
                                          color: colors.primary,
                                        ),
                                      ),
                              ),
                              title: Text(
                                str(h['title']),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '${category.isNotEmpty ? '$category • ' : ''}${str(h['read_at'])}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              onTap: () async {
                                await widget.openArticle(context, articleId);
                                load();
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}