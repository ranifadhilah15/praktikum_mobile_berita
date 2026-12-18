import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';
import 'reader.dart';

// ==========================================
// HALAMAN DETAIL BERITA
// ==========================================

class InteractiveDetail extends StatefulWidget {
  final int id;
  final Future<bool> Function() login;

  const InteractiveDetail(
    this.id, {
    super.key,
    required this.login,
  });

  @override
  State<InteractiveDetail> createState() =>
      _InteractiveDetailState();
}

class _InteractiveDetailState
    extends State<InteractiveDetail> {
  final comment = TextEditingController();

  late Future<List<dynamic>> future;

  bool busy = false;

  ColorScheme get colors =>
      Theme.of(context).colorScheme;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    future = loadInitialArticle();
  }

  // ==========================================
  // PENCATATAN TAYANGAN BERITA
  // ==========================================

  Future<List<dynamic>> loadInitialArticle() async {
    if (!api.admin) {
      try {
        await api.request(
          'POST',
          'article_view',
          id: widget.id,
        );
      } catch (e) {
        debugPrint('Gagal mencatat tayangan: $e');
      }
    }

    return Future.wait<dynamic>([
      api.detail(widget.id),
      api.list('comments', id: widget.id),
    ]);
  }

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMUAT BERITA DAN KOMENTAR
  // ==========================================

  void reload() {
    future = Future.wait([
      api.detail(widget.id),
      api.list('comments', id: widget.id),
    ]);
  }

  Future<void> refresh() async {
    setState(reload);

    try {
      await future;
    } catch (_) {
      // Kesalahan ditampilkan melalui FutureBuilder.
    }
  }

  // ==========================================
  // PROSES INTERAKSI MEMBER
  // ==========================================

  Future<void> action(
    String method,
    String endpoint, {
    int? id,
    Json? body,
  }) async {
    if (busy) return;

    if (!api.member) {
      if (api.admin) {
        notice(
          context,
          'Interaksi hanya tersedia untuk member.',
        );
        return;
      }

      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Icon(
            Icons.person_add_alt_1_rounded,
            color: colors.primary,
            size: 42,
          ),
          title: const Text(
            'Gabung dengan NewsHub',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'Masuk atau daftar untuk memberikan '
            'reaksi, menyimpan berita, dan '
            'berkomentar.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Nanti'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Masuk / Daftar'),
            ),
          ],
        ),
      );

      if (ok == true && mounted) {
        await widget.login();

        if (mounted) {
          setState(reload);
        }
      }

      return;
    }

    if (!mounted) return;

    setState(() => busy = true);

    try {
      await api.request(
        method,
        endpoint,
        id: id ?? widget.id,
        body: body,
      );

      if (!mounted) return;

      if (endpoint == 'comments' && method == 'POST') {
        comment.clear();

        FocusScope.of(context).unfocus();

        notice(
          context,
          'Komentar berhasil dikirim.',
        );
      }

      if (endpoint == 'comments' &&
          method == 'DELETE') {
        notice(
          context,
          'Komentar berhasil dihapus.',
        );
      }

      // Notifikasi laporan komentar berhasil.

      if (endpoint == 'comment_reports' &&
          method == 'POST') {
        notice(
          context,
          'Laporan berhasil dikirim dan akan '
          'ditinjau oleh admin.',
        );

        return;
      }

      if (endpoint == 'bookmarks') {
        notice(
          context,
          method == 'DELETE'
              ? 'Berita dihapus dari daftar tersimpan.'
              : 'Berita berhasil disimpan.',
        );
      }

      setState(reload);

      await future;
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // ==========================================
  // TOMBOL INTERAKSI
  // ==========================================

  Widget buildActionButton({
    required IconData icon,
    required String label,
    required Color accent,
    required bool active,
    required VoidCallback onTap,
  }) {
    final foreground =
        active ? accent : colors.onSurfaceVariant;

    return Material(
      color: active
          ? accent.withValues(
              alpha: isDark ? 0.18 : 0.10,
            )
          : Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: active
                  ? accent.withValues(alpha: 0.55)
                  : colors.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: foreground,
                size: 22,
              ),
              const SizedBox(width: 9),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // PANEL LIKE, DISLIKE DAN BOOKMARK
  // ==========================================

  Widget buildInteractions(Json a) {
    final reaction = str(a['my_reaction']);
    final saved = a['bookmarked'] == true;

    final likeColor = isDark
        ? const Color(0xFF93C5FD)
        : const Color(0xFF1D4ED8);

    final dislikeColor = isDark
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFB91C1C);

    final bookmarkColor = isDark
        ? const Color(0xFF6EE7B7)
        : const Color(0xFF047857);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bagaimana pendapat Anda?',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Berikan reaksi atau simpan berita '
            'untuk dibaca kembali.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              buildActionButton(
                icon: reaction == 'like'
                    ? Icons.thumb_up_alt_rounded
                    : Icons.thumb_up_alt_outlined,
                label: '${number(a['likes'])} Like',
                accent: likeColor,
                active: reaction == 'like',
                onTap: () => action(
                  'PUT',
                  'reactions',
                  body: {
                    'reaction_type':
                        reaction == 'like'
                            ? 'none'
                            : 'like',
                  },
                ),
              ),

              buildActionButton(
                icon: reaction == 'dislike'
                    ? Icons.thumb_down_alt_rounded
                    : Icons.thumb_down_alt_outlined,
                label:
                    '${number(a['dislikes'])} Dislike',
                accent: dislikeColor,
                active: reaction == 'dislike',
                onTap: () => action(
                  'PUT',
                  'reactions',
                  body: {
                    'reaction_type':
                        reaction == 'dislike'
                            ? 'none'
                            : 'dislike',
                  },
                ),
              ),

              buildActionButton(
                icon: saved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                label: saved
                    ? 'Tersimpan'
                    : 'Simpan Berita',
                accent: bookmarkColor,
                active: saved,
                onTap: () => action(
                  saved ? 'DELETE' : 'PUT',
                  'bookmarks',
                ),
              ),
            ],
          ),

          if (busy) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const LinearProgressIndicator(),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // AVATAR PENGGUNA
  // ==========================================

  Widget buildAvatar(
    String name, {
    double size = 44,
  }) {
    final initial = name.trim().isEmpty
        ? 'U'
        : name.trim()[0].toUpperCase();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: colors.onPrimaryContainer,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FORMAT TANGGAL KOMENTAR
  // ==========================================

  String formatDate(Object? value) {
    final raw = str(value);

    final date = DateTime.tryParse(raw);

    if (date == null) return raw;

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final hour =
        date.hour.toString().padLeft(2, '0');

    final minute =
        date.minute.toString().padLeft(2, '0');

    return '${date.day} '
        '${months[date.month - 1]} '
        '${date.year} • $hour:$minute';
  }

  // ==========================================
  // KIRIM KOMENTAR
  // ==========================================

  void sendComment() {
    if (busy) return;

    final text = comment.text.trim();

    if (text.isEmpty) {
      notice(
        context,
        'Komentar tidak boleh kosong.',
      );

      return;
    }

    if (text.length > 1000) {
      notice(
        context,
        'Komentar maksimal 1000 karakter.',
      );

      return;
    }

    action(
      'POST',
      'comments',
      body: {
        'comment': text,
      },
    );
  }

  // ==========================================
  // FORM KOMENTAR MEMBER
  // ==========================================

  Widget buildCommentForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              buildAvatar(
                str(api.user?['name']),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      str(api.user?['name']),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Bagikan pendapat Anda',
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

          const SizedBox(height: 17),

          TextField(
            controller: comment,
            enabled: !busy,
            maxLength: 1000,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            textCapitalization:
                TextCapitalization.sentences,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 14,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: 'Tulis komentar Anda di sini...',
              hintStyle: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: busy ? null : sendComment,
              icon: busy
                  ? SizedBox.square(
                      dimension: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      size: 19,
                    ),
              label: Text(
                busy
                    ? 'Memproses...'
                    : 'Kirim Komentar',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // AJAKAN LOGIN UNTUK GUEST
  // ==========================================

  Widget buildGuestPrompt() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.forum_outlined,
            color: colors.onPrimaryContainer,
            size: 38,
          ),

          const SizedBox(height: 13),

          Text(
            'Ikuti Percakapan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Masuk atau daftar untuk berbagi '
            'pendapat dengan pembaca lainnya.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 13,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 17),

          FilledButton.icon(
            onPressed: busy
                ? null
                : () => action(
                      'POST',
                      'comments',
                    ),
            icon: const Icon(Icons.login_rounded),
            label: const Text(
              'Masuk untuk Berkomentar',
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HAPUS KOMENTAR MILIK SENDIRI
  // ==========================================

  Future<void> deleteComment(Json m) async {
    if (busy) return;

    final approved = await confirm(
      context,
      'Hapus komentar?',
      'Komentar Anda akan dihapus.',
    );

    if (approved && mounted) {
      await action(
        'DELETE',
        'comments',
        id: number(m['id']),
      );
    }
  }

  // ==========================================
  // FITUR LAPORKAN KOMENTAR
  // ==========================================

  Future<void> reportComment(Json m) async {
    if (busy || !api.member) return;

    if (number(m['user_id']) ==
        number(api.user?['id'])) {
      return;
    }

    const reasons = [
      'Spam',
      'Bahasa kasar',
      'Konten tidak pantas',
      'Pelecehan',
      'Lainnya',
    ];

    String selectedReason = 'Spam';

    String description = '';

    String? errorText;

    final result = await showDialog<Json>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),

              icon: Icon(
                Icons.flag_outlined,
                color: colors.error,
                size: 38,
              ),

              title: const Text(
                'Laporkan Komentar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),

              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bantu kami menjaga diskusi '
                        'tetap aman dan nyaman.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              str(m['name']),
                              style: TextStyle(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              str(m['comment']),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Alasan Laporan',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        initialValue: selectedReason,
                        isExpanded: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.flag_outlined,
                          ),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                        ),
                        items: reasons.map((reason) {
                          return DropdownMenuItem<String>(
                            value: reason,
                            child: Text(reason),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          updateDialog(() {
                            selectedReason = value;
                            errorText = null;
                          });
                        },
                      ),

                      const SizedBox(height: 18),

                      TextField(
                        maxLength: 500,
                        minLines: 3,
                        maxLines: 5,
                        keyboardType:
                            TextInputType.multiline,
                        textCapitalization:
                            TextCapitalization.sentences,
                        onChanged: (value) {
                          description = value;

                          if (errorText != null) {
                            updateDialog(() {
                              errorText = null;
                            });
                          }
                        },
                        decoration: InputDecoration(
                          labelText:
                              'Keterangan tambahan',
                          hintText:
                              'Jelaskan alasan laporan...',
                          errorText: errorText,
                          helperText:
                              selectedReason == 'Lainnya'
                                  ? 'Wajib diisi'
                                  : 'Opsional',
                          filled: true,
                          fillColor: Theme.of(context)
                              .scaffoldBackgroundColor,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Informasi laporan.

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color:
                                  colors.onPrimaryContainer,
                              size: 20,
                            ),

                            const SizedBox(width: 9),

                            Expanded(
                              child: Text(
                                'Laporan akan ditinjau '
                                'oleh admin NewsHub.',
                                style: TextStyle(
                                  color: colors
                                      .onPrimaryContainer,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),

                FilledButton.icon(
                  onPressed: () {
                    if (selectedReason == 'Lainnya' &&
                        description.trim().isEmpty) {
                      updateDialog(() {
                        errorText =
                            'Keterangan wajib diisi';
                      });

                      return;
                    }

                    if (description.trim().length > 500) {
                      updateDialog(() {
                        errorText =
                            'Maksimal 500 karakter';
                      });

                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      <String, dynamic>{
                        'reason': selectedReason,
                        'description': description.trim(),
                      },
                    );
                  },
                  icon: const Icon(
                    Icons.flag_outlined,
                    size: 19,
                  ),
                  label: const Text(
                    'Kirim Laporan',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted || busy) return;

    await action(
      'POST',
      'comment_reports',
      id: number(m['id']),
      body: result,
    );
  }

  // ==========================================
  // CARD KOMENTAR
  // ==========================================

  Widget buildCommentCard(Json m) {
    final userName = str(m['name']);

    final ownComment = api.member &&
        number(m['user_id']) ==
            number(api.user?['id']);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildAvatar(userName),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment:
                      WrapCrossAlignment.center,
                  children: [
                    Text(
                      userName.isEmpty
                          ? 'Pengguna NewsHub'
                          : userName,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    if (ownComment)
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Anda',
                          style: TextStyle(
                            color:
                                colors.onPrimaryContainer,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(
                  formatDate(m['created_at']),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 12),

                SelectableText(
                  str(m['comment']),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),

          // Komentar sendiri dapat dihapus.

          if (ownComment)
            IconButton(
              tooltip: 'Hapus komentar',
              onPressed: busy
                  ? null
                  : () => deleteComment(m),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colors.error,
                size: 21,
              ),
            )

          // Komentar pengguna lain dapat dilaporkan.

          else if (api.member)
            IconButton(
              tooltip: 'Laporkan komentar',
              onPressed: busy
                  ? null
                  : () => reportComment(m),
              icon: Icon(
                Icons.flag_outlined,
                color: colors.onSurfaceVariant,
                size: 21,
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN KOMENTAR KOSONG
  // ==========================================

  Widget buildEmptyComments() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              color: colors.onPrimaryContainer,
              size: 36,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Belum Ada Komentar',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Jadilah yang pertama memberikan '
            'pendapat pada berita ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PANEL DISKUSI PEMBACA
  // ==========================================

  Widget buildDiscussion(List<Json> comments) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.forum_rounded,
                  color: colors.onPrimaryContainer,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Diskusi Pembaca',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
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
                  borderRadius:
                      BorderRadius.circular(30),
                ),
                child: Text(
                  '${comments.length}',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Bagikan pendapat dan berdiskusi '
            'dengan pembaca lainnya.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          if (api.member)
            buildCommentForm()
          else if (!api.admin)
            buildGuestPrompt(),

          const SizedBox(height: 22),

          const Divider(),

          const SizedBox(height: 15),

          if (comments.isEmpty)
            buildEmptyComments()
          else
            ...comments.map(
              (m) => buildCommentCard(m),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // PANEL ISI ARTIKEL DAN JUMLAH TAYANGAN
  // ==========================================

  Widget buildArticle(Json a) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ArticleBody(a),

          const SizedBox(height: 20),

          Divider(
            color: colors.outlineVariant,
          ),

          const SizedBox(height: 12),

          // FITUR BARU - JUMLAH TAYANGAN

          Row(
            children: [
              Icon(
                Icons.visibility_outlined,
                color: colors.primary,
                size: 20,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  '${number(a['views'])} tayangan',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // LOADING
  // ==========================================

  Widget buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: CircularProgressIndicator(
                color: colors.primary,
                strokeWidth: 3,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Memuat berita...',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Mohon tunggu sebentar.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA DETAIL BERITA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,

        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.newspaper_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),

            const SizedBox(width: 11),

            Flexible(
              child: Text.rich(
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
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Muat ulang berita',
            onPressed: busy ? null : refresh,
            icon: Icon(
              Icons.refresh_rounded,
              color: colors.primary,
            ),
          ),

          const SizedBox(width: 12),
        ],

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colors.outlineVariant,
          ),
        ),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (c, s) {
          if (s.connectionState !=
                  ConnectionState.done &&
              !s.hasData) {
            return buildLoading();
          }

          if (s.hasError) {
            return LoadError(
              s.error!,
              () => setState(reload),
            );
          }

          if (!s.hasData) {
            return buildLoading();
          }

          final a = s.data![0] as Json;

          final comments =
              s.data![1] as List<Json>;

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
                      maxWidth: 900,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.article_outlined,
                              color: colors.primary,
                              size: 19,
                            ),

                            const SizedBox(width: 8),

                            Text(
                              'DETAIL BERITA',
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        buildArticle(a),

                        const SizedBox(height: 22),

                        buildInteractions(a),

                        const SizedBox(height: 22),

                        buildDiscussion(comments),

                        const SizedBox(height: 30),

                        Text(
                          'Explore. Read. Discover.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '© 2026 NewsHub',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 20),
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