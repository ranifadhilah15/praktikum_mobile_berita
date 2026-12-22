import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'ui.dart';
import 'reader.dart';
import 'auth.dart';
import 'admin.dart';
import 'member.dart';
import 'history.dart';
import 'notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    NewsHub(
      prefs: prefs,
      initialScale: prefs.getDouble('news_text_scale') ?? 1.0,
    ),
  );
}

class NewsHub extends StatefulWidget {
  final SharedPreferences prefs;
  final double initialScale;

  const NewsHub({
    super.key,
    required this.prefs,
    required this.initialScale,
  });

  @override
  State<NewsHub> createState() => _NewsHubState();
}

class _NewsHubState extends State<NewsHub> {
  ThemeMode themeMode = ThemeMode.light;

  late double textScale;

  @override
  void initState() {
    super.initState();

    textScale = [0.9, 1.0, 1.2].contains(widget.initialScale)
        ? widget.initialScale
        : 1.0;
  }

  Future<void> changeTextScale(double value) async {
    setState(() {
      textScale = value;
    });

    final saved = await widget.prefs.setDouble(
      'news_text_scale',
      value,
    );

    if (!saved) {
      throw Exception('Pengaturan ukuran teks gagal disimpan');
    }
  }

  void toggleTheme() {
    setState(() {
      themeMode = themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NewsHub',
      theme: newsTheme,
      darkTheme: newsDarkTheme,
      themeMode: themeMode,
      themeAnimationDuration:
          const Duration(milliseconds: 350),
      themeAnimationCurve: Curves.easeInOut,

      builder: (context, child) {
        final media = MediaQuery.of(context);

        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(
              media.textScaler.scale(16) /
                  16 *
                  textScale,
            ),
          ),
          child: child!,
        );
      },

      home: Hub(
        toggleTheme: toggleTheme,
        textScale: textScale,
        changeTextScale: changeTextScale,
      ),
    );
  }
}

// ==========================================
// HALAMAN UTAMA
// ==========================================

class Hub extends StatefulWidget {
  final VoidCallback toggleTheme;
  final double textScale;
  final Future<void> Function(double) changeTextScale;

  const Hub({
    super.key,
    required this.toggleTheme,
    required this.textScale,
    required this.changeTextScale,
  });

  @override
  State<Hub> createState() => _HubState();
}

class _HubState extends State<Hub> {
  int tab = 0;

  ColorScheme get colors =>
      Theme.of(context).colorScheme;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  void changed() {
    if (mounted) {
      setState(() => tab = 0);
    }
  }

  String get roleName {
    if (api.admin) return 'Administrator';
    if (api.member) return 'Member';
    return 'Guest';
  }

  // ==========================================
  // LOGIN
  // ==========================================

  Future<bool> login() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AuthPage(),
      ),
    );

    if (ok == true) {
      changed();
      return true;
    }

    return false;
  }

  // ==========================================
  // DETAIL BERITA (+ CATAT RIWAYAT OTOMATIS)
  // ==========================================

  Future<void> recordHistory(int id) async {
    final uid = number(api.user?['id']);
    if (uid <= 0 || api.token == null) return;
    try {
      await api.addHistory(uid, id);
    } catch (e) {
      debugPrint('Gagal mencatat riwayat baca: $e');
    }
  }

  Future<void> openArticle(
    BuildContext c,
    int id,
  ) async {
    recordHistory(id);

    await Navigator.push(
      c,
      MaterialPageRoute(
        builder: (_) => InteractiveDetail(
          id,
          login: login,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  // ==========================================
  // KELOLA MEMBER
  // ==========================================

  void openMembers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text(
              'Kelola Member',
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          body: const ManagePage('members'),
        ),
      ),
    );
  }

  // ==========================================
  // LOGO NEWSHUB
  // ==========================================

  Widget buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 47,
          height: 47,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1D4ED8),
                Color(0xFF3B82F6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB)
                    .withValues(alpha: 0.20),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.newspaper_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),

              Text(
                'Explore. Read. Discover.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // IDENTITAS ROLE PADA HEADER
  // ==========================================

  Widget buildRoleBadge() {
    final userName = str(api.user?['name']);
    final avatarUrl = str(api.user?['avatar_url']);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: api.user != null ? 10 : 13,
        vertical: api.user != null ? 7 : 10,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (api.user != null)
            UserAvatar(
              name: userName,
              avatarUrl: avatarUrl,
              size: 24,
            )
          else
            Icon(
              Icons.person_outline_rounded,
              color: colors.onPrimaryContainer,
              size: 18,
            ),

          const SizedBox(width: 7),

          Text(
            roleName,
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // LIGHT MODE DAN DARK MODE
  // ==========================================

  Widget buildThemeButton() {
    return Semantics(
      button: true,
      label: isDark
          ? 'Aktifkan Light Mode'
          : 'Aktifkan Dark Mode',
      child: Material(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: widget.toggleTheme,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedSwitcher(
                duration:
                    const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: child,
                  );
                },
                child: Icon(
                  isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  key: ValueKey(isDark),
                  color: colors.onPrimaryContainer,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // HEADER APLIKASI
  // ==========================================

  PreferredSizeWidget buildAppBar(bool wide) {
    return AppBar(
      toolbarHeight: 80,
      titleSpacing: 20,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      title: buildLogo(),

      actions: [
        if (wide) ...[
          buildRoleBadge(),
          const SizedBox(width: 15),
        ],

        if (api.admin)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              tooltip: 'Kelola Member',
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              onPressed: openMembers,
              icon: Icon(
                Icons.people_alt_outlined,
                color: colors.primary,
              ),
            ),
          ),

        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: IconButton(
            tooltip: 'Riwayat Baca',
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: Icon(
              Icons.history_rounded,
              color: colors.primary,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryPage(
                    api: api,
                    userId: number(api.user?['id']),
                    openArticle: openArticle,
                  ),
                ),
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Notifikasi Aktivitas',
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: Icon(
              Icons.notifications_outlined,
              color: colors.primary,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NotificationsPage(
                    api: api,
                    userId: number(api.user?['id']),
                    openArticle: openArticle,
                  ),
                ),
              );
            },
          ),
        ),

        buildThemeButton(),

        const SizedBox(width: 18),
      ],

      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: colors.outlineVariant,
        ),
      ),
    );
  }

  // ==========================================
  // PENGATURAN UKURAN TEKS
  // ==========================================

  Widget buildTextSettings() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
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
            'Pengaturan Tampilan',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Sesuaikan tampilan untuk kenyamanan membaca.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.format_size_rounded,
                  color: colors.onPrimaryContainer,
                  size: 26,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ukuran Teks',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Atur ukuran tulisan aplikasi.',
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

          const SizedBox(height: 20),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              buildTextSizeOption('Kecil', 0.9, 13),
              buildTextSizeOption('Normal', 1.0, 16),
              buildTextSizeOption('Besar', 1.2, 20),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.primaryContainer
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.outlineVariant,
              ),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Pratinjau Teks',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Teknologi dan Pendidikan',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Perkembangan teknologi memberikan '
                  'banyak manfaat dalam kehidupan '
                  'sehari-hari.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () async {
                try {
                  await widget.changeTextScale(1.0);
                } catch (e) {
                  if (mounted) notice(context, e);
                }
              },
              icon: const Icon(
                Icons.restart_alt_rounded,
              ),
              label: const Text('Reset ke Normal'),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PILIHAN UKURAN TEKS
  // ==========================================

  Widget buildTextSizeOption(
    String label,
    double value,
    double fontSize,
  ) {
    final selected = widget.textScale == value;

    return ChoiceChip(
      selected: selected,
      showCheckmark: true,
      selectedColor: colors.primaryContainer,

      label: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          color: selected
              ? colors.onPrimaryContainer
              : colors.onSurface,
          fontWeight: selected
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),

      onSelected: (_) async {
        try {
          await widget.changeTextScale(value);
        } catch (e) {
          if (mounted) notice(context, e);
        }
      },
    );
  }

  // ==========================================
  // PROFIL MENYATU DENGAN PENGATURAN TEKS
  // ==========================================

  Widget buildProfileWithTextSettings() {
    return ProfilePage(
      changed: changed,
      profileUpdated: () {
        if (mounted) setState(() {});
      },
      textSettings: buildTextSettings(),
    );
  }

  // ==========================================
  // HALAMAN GUEST
  // ==========================================

  Widget buildGuestPage() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 480,
          ),

          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: colors.outlineVariant,
              ),
            ),

            clipBehavior: Clip.antiAlias,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),

                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF1E3A8A),
                        Color(0xFF2563EB),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),

                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(28),
                        ),

                        child: const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Welcome to NewsHub',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Your daily source of inspiration.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFDBEAFE),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Text(
                        'Selamat Datang!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Masuk atau buat akun untuk '
                        'menikmati pengalaman membaca '
                        'yang lebih personal.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 14,
                          height: 1.7,
                        ),
                      ),

                      const SizedBox(height: 25),

                      buildBenefit(
                        Icons.bookmark_border_rounded,
                        'Simpan Berita Favorit',
                        'Baca kembali berita kapan saja.',
                      ),

                      const SizedBox(height: 14),

                      buildBenefit(
                        Icons.chat_bubble_outline_rounded,
                        'Berikan Komentar',
                        'Bagikan pendapat pada berita.',
                      ),

                      const SizedBox(height: 14),

                      buildBenefit(
                        Icons.thumb_up_alt_outlined,
                        'Berikan Reaksi',
                        'Berinteraksi dengan artikel.',
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: login,
                          icon: const Icon(
                            Icons.login_rounded,
                          ),
                          label: const Text(
                            'Login / Register',
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextButton(
                        onPressed: () {
                          setState(() => tab = 0);
                        },
                        child: const Text(
                          'Lanjut sebagai Guest',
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
    );
  }

  Widget buildBenefit(
    IconData icon,
    String title,
    String description,
  ) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: colors.onPrimaryContainer,
            size: 22,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                description,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // NAVIGASI BAWAH
  // ==========================================

  Widget buildBottomNavigation(
    List<NavigationDestination> destinations,
    int selected,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.outlineVariant,
          ),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.20 : 0.05,
            ),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),

      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 850,
            ),

            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: colors.surface,
                indicatorColor: colors.primaryContainer,
                elevation: 0,
                height: 76,

                iconTheme:
                    WidgetStateProperty.resolveWith(
                  (states) {
                    final active = states.contains(
                      WidgetState.selected,
                    );

                    return IconThemeData(
                      color: active
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      size: 24,
                    );
                  },
                ),

                labelTextStyle:
                    WidgetStateProperty.resolveWith(
                  (states) {
                    final active = states.contains(
                      WidgetState.selected,
                    );

                    return TextStyle(
                      color: active
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: active
                          ? FontWeight.w800
                          : FontWeight.w500,
                    );
                  },
                ),
              ),

              child: NavigationBar(
                selectedIndex: selected,
                labelBehavior:
                    NavigationDestinationLabelBehavior
                        .alwaysShow,

                onDestinationSelected: (index) {
                  setState(() {
                    tab = index;
                  });
                },

                destinations: destinations,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // NAVIGASI BERDASARKAN ROLE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= 850;

    final pages = <Widget>[];
    final destinations = <NavigationDestination>[];

    void add(
      Widget page,
      IconData icon,
      IconData selectedIcon,
      String label,
    ) {
      pages.add(page);

      destinations.add(
        NavigationDestination(
          icon: Icon(icon),
          selectedIcon: Icon(
            selectedIcon,
            color: colors.primary,
          ),
          label: label,
        ),
      );
    }

    if (api.admin) {
      add(
        const Dashboard(),
        Icons.dashboard_outlined,
        Icons.dashboard_rounded,
        'Dashboard',
      );

      add(
        const ManagePage('articles'),
        Icons.newspaper_outlined,
        Icons.newspaper_rounded,
        'Berita',
      );

      add(
        const ManagePage('categories'),
        Icons.category_outlined,
        Icons.category_rounded,
        'Kategori',
      );

      add(
        const ManagePage('moderation'),
        Icons.chat_bubble_outline,
        Icons.chat_bubble_rounded,
        'Komentar',
      );

      add(
        buildProfileWithTextSettings(),
        Icons.person_outline,
        Icons.person_rounded,
        'Profil',
      );
    } else {
      add(
        ReaderPage(
          openArticle: openArticle,
        ),
        Icons.home_outlined,
        Icons.home_rounded,
        'Beranda',
      );

      add(
        ReaderPage(
          openArticle: openArticle,
          explore: true,
        ),
        Icons.explore_outlined,
        Icons.explore_rounded,
        'Eksplorasi',
      );

      if (api.member) {
        add(
          ReaderPage(
            openArticle: openArticle,
            saved: true,
          ),
          Icons.bookmark_border_rounded,
          Icons.bookmark_rounded,
          'Tersimpan',
        );
      }

      if (api.user != null) {
        add(
          buildProfileWithTextSettings(),
          Icons.person_outline,
          Icons.person_rounded,
          'Profil',
        );
      } else {
        add(
          buildGuestPage(),
          Icons.login,
          Icons.login_rounded,
          'Masuk',
        );
      }
    }

    final selected =
        tab < pages.length ? tab : 0;

    return Scaffold(
      appBar: buildAppBar(wide),

      body: KeyedSubtree(
        key: ValueKey(
          '${api.role}-$selected',
        ),
        child: pages[selected],
      ),

      bottomNavigationBar: buildBottomNavigation(
        destinations,
        selected,
      ),
    );
  }
}