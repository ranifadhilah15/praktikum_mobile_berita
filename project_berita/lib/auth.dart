
import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';

// ==========================================
// HALAMAN LOGIN DAN REGISTER
// ==========================================

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final confirmPass = TextEditingController();

  bool register = false;
  bool busy = false;
  bool hidden = true;
  bool confirmHidden = true;

  ColorScheme get colors =>
      Theme.of(context).colorScheme;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    confirmPass.dispose();
    super.dispose();
  }

  // ==========================================
  // PROSES LOGIN DAN REGISTER
  // ==========================================

  Future<void> submit() async {
    if (busy) return;

    if (!form.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => busy = true);

    try {
      if (register) {
        await api.register(
          name.text.trim(),
          email.text.trim(),
          pass.text,
          confirmPassword: confirmPass.text,
        );

        if (!mounted) return;

        setState(() {
          register = false;
          hidden = true;
          confirmHidden = true;
          pass.clear();
          confirmPass.clear();
        });

        notice(
          context,
          'Akun berhasil dibuat. Silakan masuk.',
        );
      } else {
        await api.login(
          email.text.trim(),
          pass.text,
        );

        if (!mounted) return;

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
  // PERGANTIAN LOGIN DAN REGISTER
  // ==========================================

  void switchMode() {
    if (busy) return;

    FocusScope.of(context).unfocus();

    form.currentState?.reset();

    setState(() {
      register = !register;
      hidden = true;
      confirmHidden = true;
      pass.clear();
      confirmPass.clear();
    });
  }

  // ==========================================
  // PANEL BRANDING NEWSHUB
  // ==========================================

  Widget buildBranding(bool wide) {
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
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -80,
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

          Positioned(
            left: -65,
            bottom: -70,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(wide ? 38 : 25),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 49,
                      height: 49,
                      decoration: BoxDecoration(
                        color: Colors.white
                            .withValues(alpha: 0.18),
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.newspaper_rounded,
                        color: Colors.white,
                        size: 29,
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Expanded(
                      child: Text(
                        'NewsHub.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: wide ? 45 : 25),

                if (wide) ...[
                  Center(
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        color: Colors.white
                            .withValues(alpha: 0.12),
                        borderRadius:
                            BorderRadius.circular(40),
                        border: Border.all(
                          color: Colors.white
                              .withValues(alpha: 0.20),
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        color: Colors.white,
                        size: 95,
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),
                ],

                Text(
                  'Satu Tempat,\nSejuta Wawasan.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: wide ? 37 : 28,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    letterSpacing: -1,
                  ),
                ),

                const SizedBox(height: 15),

                const Text(
                  'Baca lebih luas. Temukan informasi '
                  'menarik dan jadilah bagian dari '
                  'komunitas pembaca NewsHub.',
                  style: TextStyle(
                    color: Color(0xFFE0EAFF),
                    fontSize: 14,
                    height: 1.7,
                  ),
                ),

                if (wide) ...[
                  const SizedBox(height: 30),

                  buildBrandFeature(
                    Icons.public_rounded,
                    'Jelajahi berbagai kategori berita',
                  ),

                  const SizedBox(height: 15),

                  buildBrandFeature(
                    Icons.bookmark_border_rounded,
                    'Simpan artikel favorit Anda',
                  ),

                  const SizedBox(height: 15),

                  buildBrandFeature(
                    Icons.chat_bubble_outline_rounded,
                    'Berinteraksi dengan berita',
                  ),
                ],

                const SizedBox(height: 25),

                const Text(
                  'Explore. Read. Discover.',
                  style: TextStyle(
                    color: Color(0xFFDBEAFE),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBrandFeature(
    IconData icon,
    String text,
  ) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TOMBOL PILIH LOGIN / REGISTER
  // ==========================================

  Widget buildModeSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: buildModeButton(
              'Masuk',
              !register,
              Icons.login_rounded,
              () {
                if (register) switchMode();
              },
            ),
          ),

          Expanded(
            child: buildModeButton(
              'Daftar',
              register,
              Icons.person_add_alt_1_rounded,
              () {
                if (!register) switchMode();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildModeButton(
    String text,
    bool active,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: active
          ? colors.primary
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 5,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: active
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
              ),

              const SizedBox(width: 7),

              Text(
                text,
                style: TextStyle(
                  color: active
                      ? colors.onPrimary
                      : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FORM LOGIN DAN REGISTER
  // ==========================================

  Widget buildForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(28),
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
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Icon(
                  register
                      ? Icons.person_add_alt_1_rounded
                      : Icons.waving_hand_rounded,
                  color: colors.onPrimaryContainer,
                  size: 32,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              register
                  ? 'Buat Akun Baru'
                  : 'Selamat Datang!',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 29,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.7,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              register
                  ? 'Daftar dan mulai perjalanan Anda '
                    'sebagai pembaca NewsHub.'
                  : 'Masuk ke akun Anda untuk menikmati '
                    'seluruh fitur NewsHub.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 25),

            buildModeSelector(),

            const SizedBox(height: 25),

            if (register) ...[
              buildLabel('Nama Lengkap'),

              const SizedBox(height: 9),

              TextFormField(
                controller: name,
                enabled: !busy,
                textCapitalization:
                    TextCapitalization.words,
                textInputAction: TextInputAction.next,
                style: TextStyle(
                  color: colors.onSurface,
                ),
                decoration: const InputDecoration(
                  hintText: 'Masukkan nama lengkap',
                  prefixIcon:
                      Icon(Icons.person_outline_rounded),
                ),
                validator: (s) =>
                    (s ?? '').trim().length < 2
                        ? 'Masukkan nama lengkap'
                        : null,
              ),

              const SizedBox(height: 18),
            ],

            buildLabel('Alamat Email'),

            const SizedBox(height: 9),

            TextFormField(
              controller: email,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              style: TextStyle(
                color: colors.onSurface,
              ),
              decoration: const InputDecoration(
                hintText: 'contoh@email.com',
                prefixIcon:
                    Icon(Icons.mail_outline_rounded),
              ),
              validator: (s) {
                final value = (s ?? '').trim();

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(value)) {
                  return 'Masukkan email yang valid';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            buildLabel('Password'),

            const SizedBox(height: 9),

            TextFormField(
              controller: pass,
              enabled: !busy,
              obscureText: hidden,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: register
                  ? TextInputAction.next
                  : TextInputAction.done,
              onFieldSubmitted: (_) {
                if (!register && !busy) submit();
              },
              style: TextStyle(
                color: colors.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Minimal 8 karakter',
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                ),
                suffixIcon: IconButton(
                  tooltip: hidden
                      ? 'Tampilkan password'
                      : 'Sembunyikan password',
                  onPressed: busy
                      ? null
                      : () {
                          setState(() {
                            hidden = !hidden;
                          });
                        },
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              validator: (s) =>
                  (s ?? '').length < 8
                      ? 'Password minimal 8 karakter'
                      : null,
            ),

            if (register) ...[
              const SizedBox(height: 18),

              buildLabel('Konfirmasi Password'),

              const SizedBox(height: 9),

              TextFormField(
                controller: confirmPass,
                enabled: !busy,
                obscureText: confirmHidden,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!busy) submit();
                },
                style: TextStyle(
                  color: colors.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Ulangi password Anda',
                  prefixIcon: const Icon(
                    Icons.lock_reset_rounded,
                  ),
                  suffixIcon: IconButton(
                    tooltip: confirmHidden
                        ? 'Tampilkan konfirmasi password'
                        : 'Sembunyikan konfirmasi password',
                    onPressed: busy
                        ? null
                        : () {
                            setState(() {
                              confirmHidden =
                                  !confirmHidden;
                            });
                          },
                    icon: Icon(
                      confirmHidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                validator: (s) {
                  final value = s ?? '';
                  if (value.isEmpty) {
                    return 'Konfirmasi password wajib diisi';
                  }
                  if (value != pass.text) {
                    return 'Konfirmasi password tidak cocok';
                  }
                  return null;
                },
              ),
            ],

            const SizedBox(height: 26),

            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: busy ? null : submit,
                child: busy
                    ? Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          SizedBox.square(
                            dimension: 21,
                            child: CircularProgressIndicator(
                              color: colors.primary,
                              strokeWidth: 2.5,
                            ),
                          ),

                          const SizedBox(width: 12),

                          const Text('Memproses...'),
                        ],
                      )
                    : Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            register
                                ? Icons.person_add_rounded
                                : Icons.login_rounded,
                            size: 21,
                          ),

                          const SizedBox(width: 10),

                          Text(
                            register
                                ? 'Daftar Sekarang'
                                : 'Masuk ke NewsHub',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 20),

            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment:
                  WrapCrossAlignment.center,
              children: [
                Text(
                  register
                      ? 'Sudah punya akun?'
                      : 'Belum punya akun?',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),

                TextButton(
                  onPressed: busy ? null : switchMode,
                  child: Text(
                    register
                        ? 'Masuk'
                        : 'Daftar di sini',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Divider(),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: colors.onSurfaceVariant,
                  size: 16,
                ),

                const SizedBox(width: 7),

                Flexible(
                  child: Text(
                    'Akses akun dengan autentikasi',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ==========================================
  // LAYOUT RESPONSIF LOGIN DAN REGISTER
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          register ? 'Daftar Akun' : 'Masuk',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1100,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide =
                      constraints.maxWidth >= 850;

                  return Column(
                    children: [
                      if (wide)
                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: buildBranding(true),
                            ),

                            const SizedBox(width: 24),

                            Expanded(
                              child: buildForm(),
                            ),
                          ],
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 480,
                          ),
                          child: Column(
                            children: [
                              buildBranding(false),

                              const SizedBox(height: 20),

                              buildForm(),
                            ],
                          ),
                        ),

                      const SizedBox(height: 25),

                      Text(
                        '© 2026 NewsHub',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        'FLUTTER • REST API • MYSQL',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// HALAMAN PROFIL PENGGUNA
// ==========================================

class ProfilePage extends StatefulWidget {
  final VoidCallback changed;

  const ProfilePage({
    super.key,
    required this.changed,
  });

  @override
  State<ProfilePage> createState() =>
      _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool busy = false;

  ColorScheme get colors =>
      Theme.of(context).colorScheme;

  String get roleName =>
      api.admin ? 'Administrator' : 'Member';

  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> logout() async {
    if (busy) return;

    final approved = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Apakah Anda yakin ingin keluar '
          'dari akun NewsHub?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Batal'),
          ),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (approved != true || !mounted) return;

    setState(() => busy = true);

    try {
      await api.logout();
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
        widget.changed();
      }
    }
  }

  // ==========================================
  // EDIT NAMA PENGGUNA
  // ==========================================

  Future<void> edit() async {
    if (busy) return;

    final editForm = GlobalKey<FormState>();

    String editedName = str(api.user?['name']);

    final value = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          'Edit Nama Profil',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Form(
          key: editForm,
          child: TextFormField(
            initialValue: editedName,
            autofocus: true,
            textCapitalization:
                TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama lengkap',
              prefixIcon:
                  Icon(Icons.person_outline_rounded),
            ),
            onChanged: (value) {
              editedName = value;
            },
            validator: (s) =>
                (s ?? '').trim().length < 2
                    ? 'Masukkan nama lengkap'
                    : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Batal'),
          ),

          FilledButton(
            onPressed: () {
              if (editForm.currentState!.validate()) {
                Navigator.pop(
                  d,
                  editedName.trim(),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (value == null || !mounted) return;

    setState(() => busy = true);

    try {
      final r = await api.request(
        'PUT',
        'profile',
        body: {'name': value},
      );

      api.user = Map<String, dynamic>.from(
        r['data'] as Map,
      );

      if (mounted) {
        notice(context, 'Profil berhasil diperbarui');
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
  // HEADER PROFIL
  // ==========================================

  Widget buildProfileHeader() {
    final userName = str(api.user?['name']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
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
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 3,
              ),
            ),
            child: Center(
              child: Text(
                userName.trim().isEmpty
                    ? 'U'
                    : userName.trim()[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 43,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            userName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            str(api.user?['email']),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFE0EAFF),
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  api.admin
                      ? Icons.admin_panel_settings_rounded
                      : Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 18,
                ),

                const SizedBox(width: 7),

                Text(
                  roleName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INFORMASI AKUN
  // ==========================================

  Widget buildInfoTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: colors.onPrimaryContainer,
              size: 23,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAccountInfo() {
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
            'Informasi Akun',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Informasi pribadi akun NewsHub Anda.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 15),

          buildInfoTile(
            Icons.person_outline_rounded,
            'Nama Lengkap',
            str(api.user?['name']),
          ),

          const Divider(),

          buildInfoTile(
            Icons.mail_outline_rounded,
            'Alamat Email',
            str(api.user?['email']),
          ),

          const Divider(),

          buildInfoTile(
            Icons.shield_outlined,
            'Role Pengguna',
            roleName,
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: busy ? null : edit,
              icon: const Icon(
                Icons.edit_outlined,
              ),
              label: const Text('Edit Nama Profil'),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PENGATURAN AKUN
  // ==========================================

  Widget buildSettings() {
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
            'Pengaturan Akun',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Kelola sesi akun Anda di NewsHub.',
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
                  color: colors.errorContainer,
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: colors.onErrorContainer,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keluar dari Akun',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Akhiri sesi login Anda.',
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

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(
                  color: colors.error,
                ),
              ),
              onPressed: busy ? null : logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari NewsHub'),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA PROFIL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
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
                Text(
                  'Profil Saya',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Kelola informasi pribadi dan akun Anda.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 23),

                buildProfileHeader(),

                const SizedBox(height: 22),

                if (busy) ...[
                  const LinearProgressIndicator(),

                  const SizedBox(height: 18),
                ],

                buildAccountInfo(),

                const SizedBox(height: 22),

                buildSettings(),

                const SizedBox(height: 28),

                Text(
                  '© 2026 NewsHub',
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
  }
}
