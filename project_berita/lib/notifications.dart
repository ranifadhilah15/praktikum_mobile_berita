import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';

// ==========================================
// HALAMAN NOTIFIKASI AKTIVITAS
// ==========================================

class NotificationsPage extends StatefulWidget {
  final Api api;
  final int userId;
  final Future<void> Function(BuildContext, int)? openArticle;

  const NotificationsPage({
    super.key,
    required this.api,
    required this.userId,
    this.openArticle,
  });

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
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
        ? widget.api.getNotifications(widget.userId)
        : Future.value(<Json>[]);
  }

  Future<void> refresh() async {
    setState(reload);
    try {
      await future;
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    if (busy || !isLoggedIn) return;

    setState(() => busy = true);

    try {
      await widget.api.markNotificationsRead(widget.userId);
      if (!mounted) return;
      notice(context, 'Semua notifikasi ditandai sudah dibaca.');
      await refresh();
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  IconData notificationIcon(String type) {
    switch (type) {
      case 'like':
        return Icons.favorite_rounded;
      case 'reply':
        return Icons.reply_rounded;
      case 'article':
        return Icons.newspaper_rounded;
      default:
        return Icons.chat_bubble_rounded;
    }
  }

  Color notificationAccent(String type) {
    switch (type) {
      case 'like':
        return colors.error;
      case 'article':
        return colors.tertiary;
      default:
        return colors.primary;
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
                    Icons.notifications_outlined,
                    size: 38,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Masuk untuk Melihat Notifikasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Silakan login untuk melihat pemberitahuan berita baru dan aktivitas komentar Anda.',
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
                    Icons.notifications_none_rounded,
                    size: 46,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Ada Notifikasi',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Aktivitas terbaru akan muncul di sini.',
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

  Widget buildNotificationCard(Json n) {
    final type = str(n['type']);
    final isRead = number(n['is_read']) == 1;
    final accent = notificationAccent(type);
    final articleId = number(n['article_id']);
    final actor = str(n['actor_name']).isEmpty
        ? 'Seseorang'
        : str(n['actor_name']);

    return Card(
      elevation: 0,
      color: isRead
          ? colors.surface
          : colors.primaryContainer.withValues(alpha: 0.28),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isRead
              ? colors.outlineVariant
              : colors.primary.withValues(alpha: 0.4),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: articleId > 0 && widget.openArticle != null
            ? () => widget.openArticle!(context, articleId)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  UserAvatar(
                    name: actor,
                    avatarUrl: str(n['actor_avatar']),
                    size: 42,
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Icon(
                        notificationIcon(type),
                        color: accent,
                        size: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$actor ',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: str(n['message'])),
                        ],
                      ),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatIndonesianDate(
                        n['created_at'],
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
              if (!isRead) ...[
                const SizedBox(width: 8),
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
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
          'Notifikasi Aktivitas',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (isLoggedIn)
            IconButton(
              icon: const Icon(Icons.done_all_rounded),
              tooltip: 'Tandai semua dibaca',
              onPressed: busy ? null : markAllRead,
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
                              ...items.map(buildNotificationCard),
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
