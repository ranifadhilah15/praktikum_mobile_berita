import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';
import 'reader.dart';
import 'statistics.dart';

// ==========================================
// DASHBOARD ADMIN
// ==========================================

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late Future<Json> future;

  ColorScheme get colors => Theme.of(context).colorScheme;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = api.request('GET', 'stats');
  }

  Future<void> refresh() async {
    setState(reload);

    try {
      await future;
    } catch (_) {}
  }

  // ==========================================
  // BANNER DASHBOARD
  // ==========================================

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172554),
            Color(0xFF1D4ED8),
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
            right: -65,
            top: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.admin_panel_settings_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'ADMIN CONTROL CENTER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    UserAvatar(
                      name: str(api.user?['name']),
                      avatarUrl: str(api.user?['avatar_url']),
                      size: 56,
                      borderColor:
                          Colors.white.withValues(alpha: 0.4),
                      borderWidth: 2,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Halo, ${str(api.user?['name'])}!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Kelola berita, kategori, dan komunitas '
                  'NewsHub dalam satu dashboard.',
                  style: TextStyle(
                    color: Color(0xFFDBEAFE),
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 22),
                const Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xFF86EFAC),
                      size: 19,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Administrator',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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
  // KARTU STATISTIK
  // ==========================================

  Widget buildStatCard({
    required String label,
    required Object? value,
    required IconData icon,
    required Color accent,
  }) {
    final foreground = isDark
        ? Color.lerp(accent, Colors.white, 0.60)!
        : accent;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(
                alpha: isDark ? 0.23 : 0.10,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: foreground,
              size: 26,
            ),
          ),
          const Spacer(),
          Text(
            '${value ?? 0}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MENU AKSES CEPAT
  // ==========================================

  Widget buildQuickMenu(
    String title,
    String description,
    String type,
    IconData icon,
  ) {
    return Card(
      color: colors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: colors.primary,
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  title: Text(title),
                ),
                body: type == 'article_stats'
                    ? const NewsStatisticsPage()
                    : type == 'admin_comment_reports'
                        ? const CommentReportsPage()
                        : type == 'admin_article_reports'
                            ? const ArticleReportsPage()
                            : ManagePage(type),
              ),
            ),
          );

          if (mounted) setState(reload);
        },
      ),
    );
  }

  // ==========================================
  // TAMPILAN DASHBOARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Json>(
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

        final data = s.data!['data'] as Map;

        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1200,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      buildHeader(),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Ringkasan Portal',
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Perbarui data',
                            onPressed: refresh,
                            icon: Icon(
                              Icons.refresh_rounded,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Statistik konten dan aktivitas NewsHub.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;

                          final columns = width >= 950
                              ? 5
                              : width >= 650
                                  ? 3
                                  : width >= 280
                                      ? 2
                                      : 1;

                          return GridView.count(
                            crossAxisCount: columns,
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            mainAxisExtent: 165,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            children: [
                              buildStatCard(
                                label: 'Total Berita',
                                value: data['articles'],
                                icon: Icons.newspaper_rounded,
                                accent: const Color(0xFF2563EB),
                              ),
                              buildStatCard(
                                label: 'Kategori',
                                value: data['categories'],
                                icon: Icons.category_rounded,
                                accent: const Color(0xFF7C3AED),
                              ),
                              buildStatCard(
                                label: 'Member',
                                value: data['members'],
                                icon: Icons.people_alt_rounded,
                                accent: const Color(0xFF047857),
                              ),
                              buildStatCard(
                                label: 'Komentar',
                                value: data['comments'],
                                icon: Icons.forum_rounded,
                                accent: const Color(0xFFC2410C),
                              ),
                              buildStatCard(
                                label: 'Reaksi',
                                value: data['reactions'],
                                icon: Icons.thumb_up_alt_rounded,
                                accent: const Color(0xFFBE185D),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 30),
                      Text(
                        'Akses Cepat',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pilih menu pengelolaan portal berita.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 18),
                      buildQuickMenu(
                        'Kelola Berita',
                        'Tambah, edit, dan hapus artikel.',
                        'articles',
                        Icons.article_outlined,
                      ),
                      buildQuickMenu(
                        'Kelola Kategori',
                        'Atur kategori berita NewsHub.',
                        'categories',
                        Icons.category_outlined,
                      ),
                      buildQuickMenu(
                        'Moderasi Komentar',
                        'Pantau diskusi para pembaca.',
                        'moderation',
                        Icons.chat_bubble_outline_rounded,
                      ),

                      buildQuickMenu(
                        'Statistik Berita',
                        'Pantau tayangan dan performa berita.',
                        'article_stats',
                        Icons.analytics_outlined,
                      ),

// MENU BARU LAPORAN KOMENTAR

                      buildQuickMenu(
                        'Laporan Komentar',
                        'Tinjau laporan dari member.',
                        'admin_comment_reports',
                        Icons.flag_outlined,
                      ),

                      buildQuickMenu(
                        'Laporan Berita',
                        'Tinjau laporan artikel dari member.',
                        'admin_article_reports',
                        Icons.outlined_flag_rounded,
                      ),

                      buildQuickMenu(
                        'Kelola Member',
                        'Lihat dan kelola akun member.',
                        'members',
                        Icons.people_outline_rounded,
                      ),
                      const SizedBox(height: 25),
                      Text(
                        'Â© 2026 NewsHub â€¢ Admin Panel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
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

// ==========================================
// HALAMAN PENGELOLAAN DATA
// ==========================================

class ManagePage extends StatefulWidget {
  final String type;

  const ManagePage(
    this.type, {
    super.key,
  });

  @override
  State<ManagePage> createState() => _ManagePageState();
}

class _ManagePageState extends State<ManagePage> {
  late Future<List<Json>> future;

  final searchController = TextEditingController();

  String search = '';

  bool busy = false;

  ColorScheme get colors => Theme.of(context).colorScheme;

  bool get news => widget.type == 'articles';

  bool get cats => widget.type == 'categories';

  bool get moderation => widget.type == 'moderation';

  String get label => news
      ? 'Berita'
      : cats
          ? 'Kategori'
          : moderation
              ? 'Komentar'
              : 'Member';

  IconData get pageIcon => news
      ? Icons.newspaper_rounded
      : cats
          ? Icons.category_rounded
          : moderation
              ? Icons.forum_rounded
              : Icons.people_alt_rounded;

  String get description => news
      ? 'Kelola seluruh artikel yang diterbitkan.'
      : cats
          ? 'Atur kategori untuk mengelompokkan berita.'
          : moderation
              ? 'Pantau dan moderasi komentar pembaca.'
              : 'Kelola akun member NewsHub.';

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void reload() {
    future = api.list(widget.type);
  }

  Future<void> refresh() async {
    setState(reload);

    try {
      await future;
    } catch (_) {}
  }

  // ==========================================
  // TAMBAH DAN EDIT DATA
  // ==========================================

  Future<void> edit([Json? row]) async {
    if (busy) return;

    if (news) {
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => ArticleEditor(row: row),
        ),
      );

      if (changed == true && mounted) {
        setState(reload);
      }

      return;
    }

    if (!cats) return;

    String selectedIcon = getCategoryIconOption(
      str(row?['name']),
      str(row?['icon']),
    ).key;
    String categoryName = str(row?['name']);
    final categoryForm = GlobalKey<FormState>();

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, updateDialog) {
          final option = getCategoryIconOption(
            categoryName,
            selectedIcon,
          );
          final previewColor = categoryTextColor(
            context,
            categoryName,
            selectedIcon,
          );

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              row == null
                  ? 'Tambah Kategori'
                  : 'Edit Kategori',
            ),
            content: SizedBox(
              width: 600,
              child: SingleChildScrollView(
                child: Form(
                  key: categoryForm,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: categoryName,
                        maxLength: 60,
                        textCapitalization:
                            TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama kategori',
                          hintText:
                              'Masukkan nama kategori',
                          prefixIcon: Icon(
                            Icons.label_outline_rounded,
                          ),
                        ),
                        onChanged: (value) {
                          updateDialog(() {
                            categoryName = value;
                          });
                        },
                        validator: (value) {
                          final name =
                              (value ?? '').trim();
                          if (name.length < 2) {
                            return 'Minimal 2 karakter';
                          }
                          if (name.length > 60) {
                            return 'Maksimal 60 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CategoryIconPicker(
                        selected: selectedIcon,
                        onChanged: (value) {
                          updateDialog(() {
                            selectedIcon = value;
                          });
                        },
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: previewColor.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              option.icon,
                              color: previewColor,
                              size: 32,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                categoryName.trim().isEmpty
                                    ? 'Nama Kategori'
                                    : categoryName.trim(),
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.w800,
                                  fontSize: 15,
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
                  if (!categoryForm.currentState!
                      .validate()) {
                    return;
                  }
                  Navigator.pop(
                    dialogContext,
                    categoryName.trim(),
                  );
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );

    if (value == null || !mounted) return;

    setState(() => busy = true);

    try {
      await api.request(
        row == null ? 'POST' : 'PUT',
        'categories',
        id: row == null ? null : number(row['id']),
        body: {
          'name': value.trim(),
          'icon': selectedIcon,
        },
      );

      if (mounted) {
        notice(
          context,
          'Kategori berhasil disimpan.',
        );

        setState(reload);
      }
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // ==========================================
  // HAPUS DATA
  // ==========================================

  Future<void> remove(Json row) async {
    if (busy) return;

    final approved = await confirm(
      context,
      'Hapus $label?',
      'Data terkait dapat ikut terhapus. '
      'Apakah Anda yakin ingin melanjutkan?',
    );

    if (!approved || !mounted) return;

    setState(() => busy = true);

    try {
      await api.request(
        'DELETE',
        moderation ? 'comments' : widget.type,
        id: number(row['id']),
      );

      if (mounted) {
        notice(
          context,
          '$label berhasil dihapus.',
        );

        setState(reload);
      }
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // ==========================================
  // PENCARIAN DATA ADMIN
  // ==========================================

  List<Json> filterRows(List<Json> rows) {
    final keyword = search.trim().toLowerCase();

    if (keyword.isEmpty) return rows;

    return rows.where((row) {
      final values = [
        row['title'],
        row['name'],
        row['category'],
        row['email'],
        row['comment'],
      ];

      return values.any(
        (value) => str(value)
            .toLowerCase()
            .contains(keyword),
      );
    }).toList();
  }

  // ==========================================
  // HEADER HALAMAN
  // ==========================================

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  pageIcon,
                  color: colors.onPrimaryContainer,
                  size: 29,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola $label',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (news || cats)
                FilledButton.icon(
                  onPressed: busy ? null : () => edit(),
                  icon: const Icon(Icons.add_rounded),
                  label: Text('Tambah $label'),
                ),
              OutlinedButton.icon(
                onPressed: busy ? null : refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Perbarui'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => search = value);
            },
            style: TextStyle(
              color: colors.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'Cari ${label.toLowerCase()}...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.primary,
              ),
              suffixIcon: search.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        searchController.clear();

                        setState(() {
                          search = '';
                        });
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                      ),
                    )
                  : null,
            ),
          ),
          if (busy) ...[
            const SizedBox(height: 15),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // ICON DAN GAMBAR DATA
  // ==========================================

  Widget buildLeading(Json row) {
    if (news) {
      return SizedBox(
        width: 85,
        height: 85,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: NewsImage(
            str(row['image_url']),
            height: 85,
          ),
        ),
      );
    }

    if (cats) {
      final name = str(row['name']);
      final iconKey = str(row['icon']);

      final accent = categoryColor(name, iconKey);

      return Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          categoryIcon(name, iconKey),
          color: categoryTextColor(context, name, iconKey),
          size: 28,
        ),
      );
    }

    if (moderation) {
      return UserAvatar(
        name: str(row['name']),
        avatarUrl: str(row['user_avatar']),
        size: 50,
      );
    }

    final name = str(row['name']).trim();

    return UserAvatar(
      name: name,
      avatarUrl: str(row['avatar_url']),
      size: 52,
    );
  }

  // ==========================================
  // TAMPILAN CARD DATA
  // ==========================================

  Widget buildDataCard(Json row) {
    final title = str(
      news ? row['title'] : row['name'],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildLeading(row),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  if (news) ...[
                    CategoryBadge(
                      str(row['category']),
                      iconKey: str(row['category_icon']),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    title.isEmpty ? 'Tanpa nama' : title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  if (news) ...[
                    Text(
                      str(row['summary']).trim().isNotEmpty
                          ? str(row['summary'])
                          : str(row['content']),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      formatIndonesianDate(
                        row['created_at'],
                        withTime: true,
                      ),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ]
                  else if (cats)
                    Text(
                      'Kategori berita',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    )
                  else if (moderation) ...[
                    Text(
                      str(row['title']),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      str(row['comment']),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      formatIndonesianDate(
                        row['created_at'],
                        withTime: true,
                      ),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ] else
                    Text(
                      str(row['email']),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  if (news) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 5,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.thumb_up_alt_outlined,
                              color: colors.onSurfaceVariant,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${number(row['likes'])}',
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.thumb_down_alt_outlined,
                              color: colors.onSurfaceVariant,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${number(row['dislikes'])}',
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      if (news)
                        TextButton.icon(
                          onPressed: busy
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          BasicDetail(
                                        number(row['id']),
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 17,
                          ),
                          label: const Text('Lihat'),
                        ),
                      if (news || cats)
                        OutlinedButton.icon(
                          onPressed: busy
                              ? null
                              : () => edit(row),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 17,
                          ),
                          label: const Text('Edit'),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(
                            color: colors.error,
                          ),
                        ),
                        onPressed: busy
                            ? null
                            : () => remove(row),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 17,
                        ),
                        label: const Text('Hapus'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 45,
      ),
      child: Column(
        children: [
          Container(
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(
              search.isEmpty
                  ? Icons.inbox_outlined
                  : Icons.search_off_rounded,
              color: colors.onPrimaryContainer,
              size: 42,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            search.isEmpty
                ? 'Belum Ada Data'
                : 'Data Tidak Ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            search.isEmpty
                ? 'Belum ada ${label.toLowerCase()} '
                    'yang tersedia.'
                : 'Coba gunakan kata kunci yang berbeda.',
            textAlign: TextAlign.center,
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
  // TAMPILAN UTAMA KELOLA DATA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Json>>(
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

        final allRows = s.data ?? <Json>[];

        final rows = filterRows(allRows);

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
                    maxWidth: 1100,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      buildHeader(),
                      const SizedBox(height: 23),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Daftar $label',
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(30),
                            ),
                            child: Text(
                              '${rows.length} data',
                              style: TextStyle(
                                color:
                                    colors.onPrimaryContainer,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (rows.isEmpty)
                        buildEmpty()
                      else
                        ...rows.map(buildDataCard),
                      const SizedBox(height: 25),
                      Text(
                        'Â© 2026 NewsHub â€¢ Admin Panel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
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

// ==========================================
// DIALOG TAMBAH DAN EDIT KATEGORI
// ==========================================

class NameDialog extends StatefulWidget {
  final String initial;
  final String title;

  const NameDialog({
    super.key,
    required this.initial,
    required this.title,
  });

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  final form = GlobalKey<FormState>();

  late final ctrl = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void save() {
    if (!form.currentState!.validate()) return;

    Navigator.pop(
      context,
      ctrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      icon: Icon(
        Icons.category_rounded,
        color: colors.primary,
        size: 38,
      ),
      title: Text(
        widget.title,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Form(
        key: form,
        child: TextFormField(
          controller: ctrl,
          autofocus: true,
          maxLength: 60,
          textCapitalization:
              TextCapitalization.words,
          style: TextStyle(
            color: colors.onSurface,
          ),
          decoration: const InputDecoration(
            labelText: 'Nama kategori',
            prefixIcon: Icon(
              Icons.label_outline_rounded,
            ),
          ),
          validator: (value) {
            final name = (value ?? '').trim();

            if (name.length < 2) {
              return 'Minimal 2 karakter';
            }

            if (name.length > 60) {
              return 'Maksimal 60 karakter';
            }

            return null;
          },
          onFieldSubmitted: (_) => save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: save,
          icon: const Icon(Icons.check_rounded),
          label: const Text('Simpan'),
        ),
      ],
    );
  }
}

// ==========================================
// FORM TAMBAH DAN EDIT BERITA
// ==========================================

class ArticleEditor extends StatefulWidget {
  final Json? row;

  const ArticleEditor({
    super.key,
    this.row,
  });

  @override
  State<ArticleEditor> createState() =>
      _ArticleEditorState();
}

class _ArticleEditorState extends State<ArticleEditor> {
  final form = GlobalKey<FormState>();

  late final title = TextEditingController(
    text: str(widget.row?['title']),
  );

  late final content = TextEditingController(
    text: str(widget.row?['content']),
  );

  final List<TextEditingController> imageCtrls = [];

  late Future<List<Json>> cats;

  int? category;

  bool busy = false;

  ColorScheme get colors => Theme.of(context).colorScheme;

  bool get editing => widget.row != null;

  @override
  void initState() {
    super.initState();

    category = widget.row == null
        ? null
        : number(widget.row!['category_id']);

    final initialImages = widget.row == null
        ? <String>[]
        : parseArticleImages(widget.row!);

    if (initialImages.isEmpty) {
      imageCtrls.add(TextEditingController());
    } else {
      for (final url in initialImages) {
        imageCtrls.add(TextEditingController(text: url));
      }
    }

    cats = api.list('categories');
  }

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    for (final ctrl in imageCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  List<String> get collectedImages => imageCtrls
      .map((c) => c.text.trim())
      .where((u) => u.isNotEmpty)
      .toList();

  void addImageField() {
    setState(() {
      imageCtrls.add(TextEditingController());
    });
  }

  void removeImageField(int index) {
    setState(() {
      if (imageCtrls.length <= 1) {
        imageCtrls.first.clear();
      } else {
        final ctrl = imageCtrls.removeAt(index);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ctrl.dispose();
        });
      }
    });
  }

  void moveImageField(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= imageCtrls.length) return;
    setState(() {
      final item = imageCtrls.removeAt(index);
      imageCtrls.insert(target, item);
    });
  }

  // ==========================================
  // SIMPAN BERITA KE DATABASE
  // ==========================================

  Future<void> save() async {
    if (busy) return;

    if (!form.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => busy = true);

    try {
      final images = collectedImages;

      await api.request(
        editing ? 'PUT' : 'POST',
        'articles',
        id: editing
            ? number(widget.row!['id'])
            : null,
        body: {
          'title': title.text.trim(),
          'content': content.text.trim(),
          'image_url': images.isEmpty ? '' : images.first,
          'images': images,
          'category_id': category,
        },
      );

      if (mounted) {
        notice(
          context,
          editing
              ? 'Berita berhasil diperbarui.'
              : 'Berita berhasil diterbitkan.',
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // ==========================================
  // LABEL FORM
  // ==========================================

  Widget buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  // ==========================================
  // HEADER EDITOR
  // ==========================================

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172554),
            Color(0xFF2563EB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              editing
                  ? Icons.edit_note_rounded
                  : Icons.post_add_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            editing
                ? 'Edit Berita'
                : 'Tulis Berita Baru',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Ruang redaksi untuk membuat dan '
            'menerbitkan informasi di NewsHub.',
            style: TextStyle(
              color: Color(0xFFDBEAFE),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FORM INFORMASI BERITA
  // ==========================================

  Widget buildEditorForm(List<Json> rows) {
    final selected = rows.any(
      (r) => number(r['id']) == category,
    )
        ? category
        : null;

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
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            Text(
              'Informasi Berita',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lengkapi informasi sebelum berita diterbitkan.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 25),
            buildLabel('Judul Berita'),
            const SizedBox(height: 9),
            TextFormField(
              controller: title,
              enabled: !busy,
              maxLength: 180,
              style: TextStyle(
                color: colors.onSurface,
              ),
              decoration: const InputDecoration(
                hintText: 'Masukkan judul berita',
                prefixIcon: Icon(
                  Icons.title_rounded,
                ),
              ),
              validator: (value) =>
                  (value ?? '').trim().length < 5
                      ? 'Minimal 5 karakter'
                      : null,
            ),
            const SizedBox(height: 15),
            buildLabel('Kategori Berita'),
            const SizedBox(height: 9),
            DropdownButtonFormField<int>(
              initialValue: selected,
              isExpanded: true,
              dropdownColor: colors.surface,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 14,
              ),
              decoration: const InputDecoration(
                hintText: 'Pilih kategori',
                prefixIcon: Icon(
                  Icons.category_outlined,
                ),
              ),
              items: rows.map((r) {
                final name = str(r['name']);
                final iconKey = str(r['icon']);

                return DropdownMenuItem<int>(
                  value: number(r['id']),
                  child: Row(
                    children: [
                      Icon(
                        categoryIcon(name, iconKey),
                        color: categoryTextColor(
                          context,
                          name,
                          iconKey,
                        ),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: busy
                  ? null
                  : (value) {
                      setState(() {
                        category = value;
                      });
                    },
              validator: (value) =>
                  value == null
                      ? 'Pilih kategori berita'
                      : null,
            ),
            const SizedBox(height: 23),
            Row(
              children: [
                Expanded(
                  child: buildLabel('URL Gambar Berita'),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Text(
                    collectedImages.isEmpty
                        ? 'Opsional'
                        : '${collectedImages.length} foto',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              'Foto pertama menjadi sampul berita. Tambahkan beberapa URL HTTPS untuk menampilkan slide.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 12),

            ...imageCtrls.asMap().entries.map((entry) {
              final i = entry.key;
              final ctrl = entry.value;

              return Padding(
                key: ObjectKey(ctrl),
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: ctrl,
                        enabled: !busy,
                        keyboardType: TextInputType.url,
                        style: TextStyle(
                          color: colors.onSurface,
                        ),
                        decoration: InputDecoration(
                          labelText: i == 0
                              ? 'Foto Utama (Sampul)'
                              : 'Foto Slide ${i + 1}',
                          hintText:
                              'https://contoh.com/gambar.jpg',
                          prefixIcon: const Icon(
                            Icons.image_outlined,
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final text = (value ?? '').trim();

                          if (text.isEmpty) return null;

                          if (text.length > 500) {
                            return 'URL maksimal 500 karakter';
                          }

                          final uri = Uri.tryParse(text);

                          if (uri == null ||
                              uri.scheme != 'https' ||
                              uri.host.isEmpty) {
                            return 'Gunakan URL HTTPS yang valid';
                          }

                          return null;
                        },
                      ),
                    ),

                    if (imageCtrls.length > 1) ...[
                      const SizedBox(width: 4),
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Geser ke atas',
                              visualDensity:
                                  VisualDensity.compact,
                              onPressed: busy || i == 0
                                  ? null
                                  : () =>
                                      moveImageField(i, -1),
                              icon: const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Geser ke bawah',
                              visualDensity:
                                  VisualDensity.compact,
                              onPressed: busy ||
                                      i ==
                                          imageCtrls.length - 1
                                  ? null
                                  : () =>
                                      moveImageField(i, 1),
                              icon: const Icon(
                                Icons
                                    .keyboard_arrow_down_rounded,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: IconButton(
                        tooltip: imageCtrls.length > 1
                            ? 'Hapus URL gambar'
                            : 'Kosongkan URL',
                        onPressed: busy
                            ? null
                            : () => removeImageField(i),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: colors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: busy ? null : addImageField,
                icon: const Icon(
                  Icons.add_photo_alternate_outlined,
                ),
                label: const Text('Tambah Foto Slide'),
              ),
            ),
            const SizedBox(height: 20),
            buildLabel('Preview Gambar'),
            const SizedBox(height: 10),
            ArticleImageSlider(
              images: collectedImages,
              height: 220,
            ),
            const SizedBox(height: 25),
            buildLabel('Isi Berita'),
            const SizedBox(height: 9),
            TextFormField(
              controller: content,
              enabled: !busy,
              minLines: 8,
              maxLines: 15,
              maxLength: 20000,
              keyboardType: TextInputType.multiline,
              textCapitalization:
                  TextCapitalization.sentences,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 14,
                height: 1.7,
              ),
              decoration: const InputDecoration(
                hintText: 'Tuliskan isi berita di sini...',
                alignLabelWithHint: true,
              ),
              validator: (value) =>
                  (value ?? '').trim().length < 20
                      ? 'Minimal 20 karakter'
                      : null,
            ),
            const SizedBox(height: 25),
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: busy ? null : save,
                icon: busy
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      )
                    : Icon(
                        editing
                            ? Icons.save_outlined
                            : Icons.publish_rounded,
                      ),
                label: Text(
                  busy
                      ? 'Menyimpan...'
                      : editing
                          ? 'Simpan Perubahan'
                          : 'Simpan dan Terbitkan',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: busy
                  ? null
                  : () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA EDITOR
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        title: Text(
          editing ? 'Edit Berita' : 'Tambah Berita',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: FutureBuilder<List<Json>>(
        future: cats,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (s.hasError) {
            return LoadError(
              s.error!,
              () => setState(
                () => cats = api.list('categories'),
              ),
            );
          }

          final rows = s.data ?? <Json>[];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 850,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      buildHeader(),
                      const SizedBox(height: 22),
                      buildEditorForm(rows),
                      const SizedBox(height: 25),
                      Text(
                        'Â© 2026 NewsHub â€¢ Ruang Redaksi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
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
// FITUR BARU: LAPORAN KOMENTAR ADMIN
// ==========================================

class CommentReportsPage extends StatefulWidget {
  const CommentReportsPage({super.key});

  @override
  State<CommentReportsPage> createState() =>
      _CommentReportsPageState();
}

class _CommentReportsPageState
    extends State<CommentReportsPage> {
  late Future<List<Json>> future;

  final searchController = TextEditingController();

  String search = '';

  String status = 'all';

  bool busy = false;

  ColorScheme get colors =>
      Theme.of(context).colorScheme;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMUAT LAPORAN DARI DATABASE
  // ==========================================

  void reload() {
    future = api.list('admin_comment_reports');
  }

  Future<void> refresh() async {
    setState(reload);

    try {
      await future;
    } catch (_) {}
  }

  // ==========================================
  // STATUS LAPORAN
  // ==========================================

  String statusLabel(String value) {
    switch (value) {
      case 'pending':
        return 'Menunggu';

      case 'resolved':
        return 'Selesai';

      case 'dismissed':
        return 'Diabaikan';

      default:
        return 'Semua';
    }
  }

  // ==========================================
  // MENANGANI LAPORAN
  // ==========================================

  Future<void> handle(
    Json row,
    String decision,
  ) async {
    if (busy) return;

    final deleting = decision == 'delete_comment';

    final title = deleting
        ? 'Hapus komentar?'
        : decision == 'resolve'
            ? 'Tandai selesai?'
            : 'Abaikan laporan?';

    final approved = await confirm(
      context,
      title,
      deleting
          ? 'Komentar dan seluruh laporan terkait '
              'akan dihapus permanen.'
          : 'Komentar tetap tersedia. Status laporan '
              'akan diperbarui.',
    );

    if (!approved || !mounted || busy) return;

    setState(() => busy = true);

    try {
      final result = await api.request(
        'PUT',
        'admin_comment_reports',
        id: number(row['id']),
        body: {
          'decision': decision,
        },
      );

      if (!mounted) return;

      notice(
        context,
        result['message'] ??
            'Laporan berhasil ditangani.',
      );

      await refresh();
    } catch (e) {
      if (mounted) {
        notice(context, e);
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // ==========================================
  // KARTU STATISTIK LAPORAN
  // ==========================================

  Widget stat(
    String label,
    int count,
    IconData icon,
  ) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: colors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CARD LAPORAN KOMENTAR
  // ==========================================

  Widget reportCard(Json row) {
    final pending = row['status'] == 'pending';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment:
                  WrapCrossAlignment.center,
              children: [
                Text(
                  "Laporan #${row['id']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Chip(
                  label: Text(
                    statusLabel(
                      str(row['status']),
                    ),
                  ),
                ),
              ],
            ),

            Text(
              str(row['article_title']),
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                UserAvatar(
                  name: str(row['comment_author']),
                  avatarUrl: str(row['comment_author_avatar']),
                  size: 26,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Penulis komentar: "
                    "${str(row['comment_author'])}",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: SelectableText(
                str(row['comment']),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                UserAvatar(
                  name: str(row['reporter_name']),
                  avatarUrl: str(row['reporter_avatar']),
                  size: 26,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Pelapor: ${str(row['reporter_name'])}",
                  ),
                ),
              ],
            ),

            Text(
              "Alasan: ${str(row['reason'])}",
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),

            if (str(row['description'])
                .trim()
                .isNotEmpty)
              Text(
                "Keterangan: "
                "${str(row['description'])}",
              ),

            Text(
              "Dilaporkan: ${formatIndonesianDate(row['created_at'], withTime: true)}",
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),

            if (str(row['reviewed_at']).isNotEmpty)
              Text(
                "Ditinjau: "
                "${formatIndonesianDate(row['reviewed_at'], withTime: true)}",
              ),

            // Tindakan hanya untuk laporan pending.

            if (pending) ...[
              const Divider(height: 28),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () => handle(
                              row,
                              'resolve',
                            ),
                    icon: const Icon(
                      Icons.check_rounded,
                    ),
                    label: const Text(
                      'Tandai Selesai',
                    ),
                  ),

                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => handle(
                              row,
                              'dismiss',
                            ),
                    child: const Text(
                      'Abaikan',
                    ),
                  ),

                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                    ),
                    onPressed: busy
                        ? null
                        : () => handle(
                              row,
                              'delete_comment',
                            ),
                    icon: const Icon(
                      Icons.delete_outline,
                    ),
                    label: const Text(
                      'Hapus Komentar',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA LAPORAN KOMENTAR
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Json>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState !=
            ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return LoadError(
            snapshot.error!,
            () => setState(reload),
          );
        }

        final all = snapshot.data ?? <Json>[];

        final keyword =
            search.trim().toLowerCase();

        // Filter berdasarkan status dan pencarian.

        final rows = all.where((r) {
          final matchStatus =
              status == 'all' ||
              r['status'] == status;

          final matchSearch = [
            'article_title',
            'comment_author',
            'reporter_name',
            'comment',
            'reason',
            'description',
          ].any(
            (key) => str(r[key])
                .toLowerCase()
                .contains(keyword),
          );

          return matchStatus && matchSearch;
        }).toList();

        int count(String value) {
          return all.where(
            (r) => r['status'] == value,
          ).length;
        }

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
                    maxWidth: 1100,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Laporan Komentar',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Tinjau laporan dan jaga '
                        'diskusi pembaca tetap nyaman.',
                      ),

                      const SizedBox(height: 16),

                      // Statistik laporan komentar.

                      LayoutBuilder(
                        builder: (
                          context,
                          constraints,
                        ) {
                          return GridView.count(
                            crossAxisCount:
                                constraints.maxWidth >= 700
                                    ? 4
                                    : constraints.maxWidth >= 300
                                        ? 2
                                        : 1,
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            mainAxisExtent: 155,
                            children: [
                              stat(
                                'Total Laporan',
                                all.length,
                                Icons.flag_outlined,
                              ),
                              stat(
                                'Menunggu',
                                count('pending'),
                                Icons.schedule,
                              ),
                              stat(
                                'Selesai',
                                count('resolved'),
                                Icons.check_circle_outline,
                              ),
                              stat(
                                'Diabaikan',
                                count('dismissed'),
                                Icons.cancel_outlined,
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Pencarian laporan komentar.

                      TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            search = value;
                          });
                        },
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.search,
                          ),
                          hintText: 'Cari laporan...',
                          suffixIcon: search.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    searchController.clear();

                                    setState(() {
                                      search = '';
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                  ),
                                )
                              : null,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Filter status laporan.

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final value in [
                            'all',
                            'pending',
                            'resolved',
                            'dismissed',
                          ])
                            ChoiceChip(
                              label: Text(
                                statusLabel(value),
                              ),
                              selected: status == value,
                              onSelected: (_) {
                                setState(() {
                                  status = value;
                                });
                              },
                            ),

                          OutlinedButton.icon(
                            onPressed: busy
                                ? null
                                : refresh,
                            icon: const Icon(
                              Icons.refresh,
                            ),
                            label: const Text(
                              'Perbarui',
                            ),
                          ),
                        ],
                      ),

                      if (busy) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],

                      const SizedBox(height: 20),

                      // Daftar laporan komentar.

                      if (rows.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Tidak ada laporan yang sesuai.',
                            ),
                          ),
                        )
                      else
                        ...rows.map(reportCard),

                      const SizedBox(height: 25),

                      Text(
                        'Â© 2026 NewsHub â€¢ Admin Panel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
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

// ==========================================
// HALAMAN LAPORAN BERITA (ARTIKEL) ADMIN
// ==========================================

class ArticleReportsPage extends StatefulWidget {
  const ArticleReportsPage({super.key});

  @override
  State<ArticleReportsPage> createState() =>
      _ArticleReportsPageState();
}

class _ArticleReportsPageState extends State<ArticleReportsPage> {
  final searchController = TextEditingController();

  late Future<Json> future;

  String status = 'all';
  String search = '';
  int? selectedArticleId;
  bool busy = false;

  ColorScheme get colors => Theme.of(context).colorScheme;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void reload() {
    future = api.adminArticleReports(status: status);
  }

  Future<void> refresh() async {
    setState(reload);

    try {
      await future;
    } catch (_) {}
  }

  String statusLabel(String value) {
    switch (value) {
      case 'pending':
        return 'Menunggu';
      case 'reviewed':
        return 'Selesai';
      case 'dismissed':
        return 'Diabaikan';
      default:
        return 'Semua';
    }
  }

  Color statusColor(String value) {
    switch (value) {
      case 'pending':
        return const Color(0xFFD97706);
      case 'reviewed':
        return const Color(0xFF047857);
      case 'dismissed':
        return colors.outline;
      default:
        return colors.primary;
    }
  }

  String formatDateId(Object? value) {
    final raw = str(value).trim();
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

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day} ${months[date.month - 1]} ${date.year} • $hour:$minute';
  }

  Future<void> handleReview(Json row, String newStatus) async {
    if (busy) return;

    final noteController = TextEditingController(
      text: str(row['admin_note']),
    );
    final isReviewed = newStatus == 'reviewed';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Icon(
            isReviewed
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            color: isReviewed
                ? const Color(0xFF047857)
                : colors.onSurfaceVariant,
            size: 36,
          ),
          title: Text(
            isReviewed ? 'Tandai Selesai?' : 'Abaikan Laporan?',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  str(row['article_title']),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  maxLength: 1000,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Catatan Admin (opsional)',
                    hintText: 'Tulis tindak lanjut atau alasan keputusan...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(isReviewed ? 'Tandai Selesai' : 'Abaikan'),
            ),
          ],
        );
      },
    );

    final note = noteController.text.trim();
    noteController.dispose();

    if (confirmed != true || !mounted || busy) return;

    setState(() => busy = true);

    try {
      final result = await api.updateArticleReport(
        number(row['id']),
        newStatus,
        adminNote: note,
      );

      if (!mounted) return;

      notice(
        context,
        result['message'] ?? 'Status laporan berita diperbarui.',
      );

      await refresh();
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> handleDelete(Json row) async {
    if (busy) return;

    final approved = await confirm(
      context,
      'Hapus laporan berita?',
      'Laporan #${row['id']} untuk "${str(row['article_title'])}" akan dihapus permanen.',
    );

    if (!approved || !mounted || busy) return;

    setState(() => busy = true);

    try {
      final result = await api.deleteArticleReport(number(row['id']));

      if (!mounted) return;

      notice(
        context,
        result['message'] ?? 'Laporan berita berhasil dihapus.',
      );

      await refresh();
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> handleDeleteArticle(Json row) async {
    if (busy) return;

    final articleId = number(row['article_id']);
    final articleTitle = str(row['article_title']);
    bool confirmed = false;

    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              icon: Icon(
                Icons.delete_forever_outlined,
                color: colors.error,
                size: 40,
              ),
              title: const Text(
                'Hapus Berita Permanen?',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      articleTitle,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Berita ini beserta seluruh laporan, foto slide, komentar, dan reaksi terkait akan terhapus permanen.',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.errorContainer.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.error.withValues(alpha: 0.35),
                        ),
                      ),
                      child: CheckboxListTile(
                        value: confirmed,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        activeColor: colors.error,
                        title: const Text(
                          'Saya yakin ingin menghapus berita ini secara permanen dan memahami tindakan ini tidak dapat dibatalkan.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onChanged: (value) {
                          setDialogState(() {
                            confirmed = value ?? false;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  ),
                  onPressed: confirmed
                      ? () => Navigator.pop(dialogContext, true)
                      : null,
                  icon: const Icon(Icons.delete_forever_outlined, size: 18),
                  label: const Text('Hapus Berita'),
                ),
              ],
            );
          },
        );
      },
    );

    if (approved != true || !mounted || busy) return;

    setState(() => busy = true);

    try {
      final result = await api.request(
        'DELETE',
        'articles',
        id: articleId,
      );

      if (!mounted) return;

      notice(
        context,
        result['message'] ?? 'Berita berhasil dihapus permanen.',
      );

      if (selectedArticleId == articleId) {
        setState(() {
          selectedArticleId = null;
        });
      }

      await refresh();
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Widget statCard(String label, int count, IconData icon, Color accent) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget reportCard(Json row) {
    final rowStatus = str(row['status']);
    final accent = statusColor(rowStatus);
    final details = str(row['details']).trim();
    final adminNote = str(row['admin_note']).trim();
    final reviewer = str(row['reviewer_name']).trim();
    final reviewedAt = str(row['reviewed_at']).trim();

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Laporan #${row['id']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel(rowStatus),
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                CategoryBadge(
                  str(row['category_name']),
                  iconKey: str(row['category_icon']),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              str(row['article_title']),
              style: TextStyle(
                color: colors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Pelapor: ${str(row['reporter_name'])} (${str(row['reporter_email'])})',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Alasan: ${str(row['reason'])}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),

            if (details.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catatan Detail Pelapor',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(details),
                  ],
                ),
              ),
            ],

            if (adminNote.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catatan Admin',
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(adminNote),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            Text(
              'Dilaporkan: ${formatDateId(row['created_at'])}',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),

            if (reviewedAt.isNotEmpty)
              Text(
                reviewer.isNotEmpty
                    ? 'Ditinjau: ${formatDateId(reviewedAt)} oleh $reviewer'
                    : 'Ditinjau: ${formatDateId(reviewedAt)}',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),

            const Divider(height: 28),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    fixedSize: const Size.fromHeight(40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  ),
                  onPressed: busy || rowStatus == 'reviewed'
                      ? null
                      : () => handleReview(row, 'reviewed'),
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: const Text('Tandai Selesai'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    fixedSize: const Size.fromHeight(40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  onPressed: busy || rowStatus == 'dismissed'
                      ? null
                      : () => handleReview(row, 'dismissed'),
                  icon: const Icon(Icons.do_not_disturb_on_outlined, size: 17),
                  label: const Text('Abaikan'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    fixedSize: const Size.fromHeight(40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  onPressed: busy
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BasicDetail(number(row['article_id'])),
                            ),
                          );
                        },
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('Lihat Berita'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    fixedSize: const Size.fromHeight(40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    foregroundColor: colors.error,
                    side: BorderSide(
                      color: colors.error.withValues(alpha: 0.5),
                    ),
                  ),
                  onPressed: busy ? null : () => handleDelete(row),
                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                  label: const Text('Hapus Laporan'),
                ),
                if (api.user?['role'] == 'admin')
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      fixedSize: const Size.fromHeight(40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                    ),
                    onPressed: busy ? null : () => handleDeleteArticle(row),
                    icon: const Icon(Icons.delete_forever_outlined, size: 17),
                    label: const Text('Hapus Berita'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Json>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return LoadError(
            snapshot.error!,
            () => setState(reload),
          );
        }

        final payload = snapshot.data ?? <String, dynamic>{};
        final statsMap = Map<String, dynamic>.from(
          (payload['stats'] as Map?) ?? const {},
        );
        final allItems = ((payload['items'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        final articleGroups = <int, Map<String, dynamic>>{};
        for (final item in allItems) {
          final aid = number(item['article_id']);
          final title = str(item['article_title']);
          final existing = articleGroups[aid];
          if (existing == null) {
            articleGroups[aid] = {
              'article_id': aid,
              'title': title,
              'count': 1,
            };
          } else {
            existing['count'] = (existing['count'] as int) + 1;
          }
        }

        final sortedArticles = articleGroups.values.toList()
          ..sort((a, b) {
            final cmp = (b['count'] as int).compareTo(a['count'] as int);
            if (cmp != 0) return cmp;
            return str(a['title'])
                .toLowerCase()
                .compareTo(str(b['title']).toLowerCase());
          });

        final filterActive = selectedArticleId != null;
        final selectedCount = filterActive
            ? ((articleGroups[selectedArticleId]?['count'] as int?) ?? 0)
            : allItems.length;

        final keyword = search.trim().toLowerCase();
        final rows = allItems.where((r) {
          final matchArticle = selectedArticleId == null ||
              number(r['article_id']) == selectedArticleId;
          if (!matchArticle) return false;

          if (keyword.isEmpty) return true;
          return [
            'article_title',
            'category_name',
            'reporter_name',
            'reporter_email',
            'reason',
            'details',
            'admin_note',
          ].any(
            (key) => str(r[key]).toLowerCase().contains(keyword),
          );
        }).toList();

        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Laporan Berita',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tinjau laporan artikel dari member dan tentukan tindak lanjut moderasi.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return GridView.count(
                            crossAxisCount: constraints.maxWidth >= 700
                                ? 4
                                : constraints.maxWidth >= 300
                                    ? 2
                                    : 1,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisExtent: 145,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            children: [
                              statCard(
                                'Total',
                                number(statsMap['total']),
                                Icons.flag_outlined,
                                colors.primary,
                              ),
                              statCard(
                                'Menunggu',
                                number(statsMap['pending']),
                                Icons.schedule_rounded,
                                const Color(0xFFD97706),
                              ),
                              statCard(
                                'Selesai',
                                number(statsMap['reviewed']),
                                Icons.check_circle_outline_rounded,
                                const Color(0xFF047857),
                              ),
                              statCard(
                                'Diabaikan',
                                number(statsMap['dismissed']),
                                Icons.cancel_outlined,
                                colors.outline,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            search = value;
                          });
                        },
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded),
                          hintText: 'Cari laporan berita...',
                          suffixIcon: search.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    searchController.clear();
                                    setState(() {
                                      search = '';
                                    });
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final value in [
                            'all',
                            'pending',
                            'reviewed',
                            'dismissed',
                          ])
                            SizedBox(
                              height: 36,
                              child: ChoiceChip(
                                label: Text(statusLabel(value)),
                                selected: status == value,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                labelPadding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                backgroundColor: colors.surface,
                                selectedColor:
                                    colors.primary.withValues(alpha: 0.12),
                                checkmarkColor: colors.primary,
                                side: BorderSide(
                                  color: status == value
                                      ? colors.primary
                                      : colors.outlineVariant,
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: status == value
                                      ? colors.primary
                                      : colors.onSurface,
                                ),
                                onSelected: (_) {
                                  if (status == value) return;
                                  setState(() {
                                    status = value;
                                    reload();
                                  });
                                },
                              ),
                            ),
                          PopupMenuButton<int>(
                            tooltip: 'Filter Berita',
                            enabled: !busy,
                            onSelected: (value) {
                              setState(() {
                                selectedArticleId = value == 0 ? null : value;
                              });
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem<int>(
                                value: 0,
                                child: Row(
                                  children: [
                                    Icon(
                                      selectedArticleId == null
                                          ? Icons.check_rounded
                                          : Icons.article_outlined,
                                      size: 18,
                                      color: selectedArticleId == null
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Semua Berita (${allItems.length} laporan)',
                                        style: TextStyle(
                                          fontWeight: selectedArticleId == null
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (sortedArticles.isNotEmpty)
                                const PopupMenuDivider(),
                              for (final group in sortedArticles)
                                PopupMenuItem<int>(
                                  value: group['article_id'] as int,
                                  child: Row(
                                    children: [
                                      Icon(
                                        selectedArticleId ==
                                                (group['article_id'] as int)
                                            ? Icons.check_rounded
                                            : Icons.newspaper_rounded,
                                        size: 18,
                                        color: selectedArticleId ==
                                                (group['article_id'] as int)
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          '${str(group['title'])} (${group['count']})',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: selectedArticleId ==
                                                    (group['article_id'] as int)
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: filterActive
                                    ? colors.primary.withValues(alpha: 0.12)
                                    : colors.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: filterActive
                                      ? colors.primary
                                      : colors.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.filter_list_rounded,
                                    size: 16,
                                    color: filterActive
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    filterActive
                                        ? 'Filter Berita ($selectedCount)'
                                        : 'Filter Berita',
                                    style: TextStyle(
                                      color: filterActive
                                          ? colors.primary
                                          : colors.onSurface,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.arrow_drop_down_rounded,
                                    size: 16,
                                    color: filterActive
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              fixedSize: const Size.fromHeight(36),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              shape: const StadiumBorder(),
                              backgroundColor:
                                  colors.primary.withValues(alpha: 0.06),
                              foregroundColor: colors.primary,
                              side: BorderSide(
                                color: colors.primary.withValues(alpha: 0.45),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: busy ? null : refresh,
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Perbarui'),
                          ),
                        ],
                      ),
                      if (busy) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],
                      const SizedBox(height: 20),
                      if (rows.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text('Tidak ada laporan berita yang sesuai.'),
                          ),
                        )
                      else
                        ...rows.map(reportCard),
                      const SizedBox(height: 25),
                      Text(
                        '© 2026 NewsHub • Admin Panel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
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
