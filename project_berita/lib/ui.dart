
import 'package:flutter/material.dart';
import 'api.dart';

const ink = Color(0xFF0F172A);
const blue = Color(0xFF2563EB);
const paper = Color(0xFFF0F5FC);
const double kNewsCardImageHeight = 200;

class AvatarPreset {
  final String id;
  final String label;
  final List<Color> colors;
  final IconData icon;

  const AvatarPreset({
    required this.id,
    required this.label,
    required this.colors,
    required this.icon,
  });
}

const List<AvatarPreset> avatarPresets = [
  AvatarPreset(
    id: 'preset:ocean',
    label: 'Samudra',
    colors: [Color(0xFF1D4ED8), Color(0xFF0EA5E9)],
    icon: Icons.person_rounded,
  ),
  AvatarPreset(
    id: 'preset:royal',
    label: 'Biru Tua',
    colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
    icon: Icons.shield_rounded,
  ),
  AvatarPreset(
    id: 'preset:forest',
    label: 'Zamrud',
    colors: [Color(0xFF047857), Color(0xFF10B981)],
    icon: Icons.eco_rounded,
  ),
  AvatarPreset(
    id: 'preset:sunset',
    label: 'Senja',
    colors: [Color(0xFFC2410C), Color(0xFFF59E0B)],
    icon: Icons.wb_sunny_rounded,
  ),
  AvatarPreset(
    id: 'preset:berry',
    label: 'Beri',
    colors: [Color(0xFF9D174D), Color(0xFFEC4899)],
    icon: Icons.auto_awesome_rounded,
  ),
  AvatarPreset(
    id: 'preset:gold',
    label: 'Emas',
    colors: [Color(0xFF92400E), Color(0xFFEAB308)],
    icon: Icons.star_rounded,
  ),
];

AvatarPreset? findAvatarPreset(String url) {
  final clean = url.trim();
  for (final preset in avatarPresets) {
    if (preset.id == clean) return preset;
  }
  return null;
}

class UserAvatar extends StatelessWidget {
  final String name;
  final String avatarUrl;
  final double size;
  final Color? borderColor;
  final double borderWidth;

  const UserAvatar({
    super.key,
    required this.name,
    this.avatarUrl = '',
    this.size = 44,
    this.borderColor,
    this.borderWidth = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cleanUrl = avatarUrl.trim();
    final preset = findAvatarPreset(cleanUrl);
    final initial = name.trim().isEmpty ? 'U' : name.trim()[0].toUpperCase();

    Widget fallback() {
      return Container(
        width: size,
        height: size,
        color: colors.primaryContainer,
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

    Widget content;
    if (preset != null) {
      content = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: preset.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          preset.icon,
          color: Colors.white,
          size: size * 0.52,
        ),
      );
    } else if (cleanUrl.startsWith('https://') ||
        cleanUrl.startsWith('http://')) {
      content = Image.network(
        cleanUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, error, stack) => fallback(),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Container(
            width: size,
            height: size,
            color: colors.primaryContainer,
            child: Center(
              child: SizedBox(
                width: size * 0.35,
                height: size * 0.35,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              ),
            ),
          );
        },
      );
    } else {
      content = fallback();
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? colors.outlineVariant,
                width: borderWidth,
              )
            : null,
      ),
      child: ClipOval(child: content),
    );
  }
}

const _indonesianMonths = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Formats a timestamp or ISO date string into Indonesian display format.
String formatIndonesianDate(Object? value, {bool withTime = false}) {
  final raw = str(value).trim();
  if (raw.isEmpty) return '';

  final date = DateTime.tryParse(raw);
  if (date == null) return raw;

  final base =
      '${date.day} ${_indonesianMonths[date.month - 1]} ${date.year}';
  if (!withTime) return base;

  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$base • $hour:$minute';
}

// DAFTAR PILIHAN IKON KATEGORI
class CategoryIconOption {
  final String key;
  final String label;
  final IconData icon;
  final Color color;

  const CategoryIconOption(
    this.key,
    this.label,
    this.icon,
    this.color,
  );
}

const categoryIconOptions = <CategoryIconOption>[
  CategoryIconOption(
    'technology',
    'Teknologi',
    Icons.memory_rounded,
    Color(0xFF4F46E5),
  ),
  CategoryIconOption(
    'education',
    'Pendidikan',
    Icons.school_rounded,
    Color(0xFF0E7490),
  ),
  CategoryIconOption(
    'health',
    'Kesehatan',
    Icons.favorite_rounded,
    Color(0xFF047857),
  ),
  CategoryIconOption(
    'sports',
    'Olahraga',
    Icons.emoji_events_rounded,
    Color(0xFFC2410C),
  ),
  CategoryIconOption(
    'business',
    'Bisnis',
    Icons.trending_up_rounded,
    Color(0xFFB45309),
  ),
  CategoryIconOption(
    'lifestyle',
    'Gaya Hidup',
    Icons.auto_awesome_rounded,
    Color(0xFFBE185D),
  ),
  CategoryIconOption(
    'politics',
    'Politik',
    Icons.account_balance_rounded,
    Color(0xFF475569),
  ),
  CategoryIconOption(
    'world',
    'Dunia',
    Icons.public_rounded,
    Color(0xFF2563EB),
  ),
  CategoryIconOption(
    'entertainment',
    'Hiburan',
    Icons.movie_rounded,
    Color(0xFF9333EA),
  ),
  CategoryIconOption(
    'music',
    'Musik',
    Icons.music_note_rounded,
    Color(0xFFDB2777),
  ),
  CategoryIconOption(
    'food',
    'Kuliner',
    Icons.restaurant_rounded,
    Color(0xFFEA580C),
  ),
  CategoryIconOption(
    'travel',
    'Wisata',
    Icons.flight_rounded,
    Color(0xFF0891B2),
  ),
  CategoryIconOption(
    'environment',
    'Lingkungan',
    Icons.eco_rounded,
    Color(0xFF16A34A),
  ),
  CategoryIconOption(
    'science',
    'Sains',
    Icons.science_rounded,
    Color(0xFF7C3AED),
  ),
  CategoryIconOption(
    'automotive',
    'Otomotif',
    Icons.directions_car_rounded,
    Color(0xFF64748B),
  ),
  CategoryIconOption(
    'finance',
    'Keuangan',
    Icons.account_balance_wallet_rounded,
    Color(0xFF15803D),
  ),
  CategoryIconOption(
    'shopping',
    'Belanja',
    Icons.shopping_bag_rounded,
    Color(0xFFC026D3),
  ),
  CategoryIconOption(
    'fashion',
    'Fashion',
    Icons.checkroom_rounded,
    Color(0xFFE11D48),
  ),
  CategoryIconOption(
    'gaming',
    'Game',
    Icons.sports_esports_rounded,
    Color(0xFF4338CA),
  ),
  CategoryIconOption(
    'photography',
    'Fotografi',
    Icons.camera_alt_rounded,
    Color(0xFF0369A1),
  ),
  CategoryIconOption(
    'art',
    'Seni',
    Icons.palette_rounded,
    Color(0xFFD97706),
  ),
  CategoryIconOption(
    'social',
    'Sosial',
    Icons.groups_rounded,
    Color(0xFF0D9488),
  ),
  CategoryIconOption(
    'news',
    'Berita',
    Icons.newspaper_rounded,
    Color(0xFF1D4ED8),
  ),
  CategoryIconOption(
    'general',
    'Umum',
    Icons.grid_view_rounded,
    Color(0xFF64748B),
  ),
];

// IKON DEFAULT BERDASARKAN NAMA KATEGORI
String defaultCategoryIcon(String name) {
  switch (name.toLowerCase().trim()) {
    case 'teknologi':
      return 'technology';
    case 'pendidikan':
      return 'education';
    case 'kesehatan':
      return 'health';
    case 'olahraga':
      return 'sports';
    case 'bisnis dan ekonomi':
    case 'bisnis':
      return 'business';
    case 'gaya hidup':
      return 'lifestyle';
    case 'politik':
      return 'politics';
    case 'dunia':
      return 'world';
    case 'hiburan':
      return 'entertainment';
    case 'musik':
      return 'music';
    case 'kuliner':
      return 'food';
    case 'wisata':
      return 'travel';
    case 'lingkungan':
      return 'environment';
    case 'sains':
      return 'science';
    case 'otomotif':
      return 'automotive';
    case 'keuangan':
      return 'finance';
    case 'belanja':
      return 'shopping';
    case 'fashion':
      return 'fashion';
    case 'game':
      return 'gaming';
    case 'fotografi':
      return 'photography';
    case 'seni':
      return 'art';
    case 'sosial':
      return 'social';
    case 'berita':
      return 'news';
    default:
      return 'general';
  }
}

// MENCARI DATA IKON KATEGORI
CategoryIconOption getCategoryIconOption(
  String name, [
  String? iconKey,
]) {
  final key = iconKey?.trim().toLowerCase() ?? '';

  for (final option in categoryIconOptions) {
    if (option.key == key) {
      return option;
    }
  }

  final defaultKey = defaultCategoryIcon(name);

  return categoryIconOptions.firstWhere(
    (option) => option.key == defaultKey,
    orElse: () => categoryIconOptions.last,
  );
}

// WARNA SETIAP KATEGORI
Color categoryColor(String name, [String? iconKey]) {
  return getCategoryIconOption(name, iconKey).color;
}

// IKON SETIAP KATEGORI
IconData categoryIcon(String name, [String? iconKey]) {
  return getCategoryIconOption(name, iconKey).icon;
}

// WARNA LABEL KATEGORI
Color categoryTextColor(
  BuildContext context,
  String name, [
  String? iconKey,
]) {
  final dark =
      Theme.of(context).brightness == Brightness.dark;

  final color = categoryColor(name, iconKey);

  return dark
      ? Color.lerp(color, Colors.white, 0.65)!
      : color;
}

// WIDGET PEMILIH IKON KATEGORI
class CategoryIconPicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const CategoryIconPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Ikon',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 480
                ? 6
                : constraints.maxWidth >= 320
                    ? 4
                    : 3;

            return GridView.builder(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              itemCount: categoryIconOptions.length,
              gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 66,
              ),
              itemBuilder: (context, index) {
                final option = categoryIconOptions[index];
                final active = selected == option.key;
                final color = dark
                    ? Color.lerp(
                        option.color,
                        Colors.white,
                        0.55,
                      )!
                    : option.color;

                return Semantics(
                  label: option.label,
                  button: true,
                  selected: active,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(13),
                      onTap: () => onChanged(option.key),
                      child: AnimatedContainer(
                        duration: const Duration(
                          milliseconds: 180,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? colors.primary.withValues(
                                  alpha: 0.10,
                                )
                              : colors.surface,
                          borderRadius:
                              BorderRadius.circular(13),
                          border: Border.all(
                            color: active
                                ? colors.primary
                                : colors.outlineVariant,
                            width: active ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: color.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(
                                    11,
                                  ),
                                ),
                                child: Icon(
                                  option.icon,
                                  color: color,
                                  size: 25,
                                ),
                              ),
                            ),
                            if (active)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: colors.primary,
                                  size: 15,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// TEMA GLOBAL
ThemeData buildNewsTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;

  final background = dark
      ? const Color(0xFF0B1120)
      : const Color(0xFFF0F5FC);

  final surface = dark
      ? const Color(0xFF182338)
      : Colors.white;

  final foreground = dark
      ? const Color(0xFFF8FAFC)
      : const Color(0xFF0F172A);

  final secondaryText = dark
      ? const Color(0xFFCBD5E1)
      : const Color(0xFF475569);

  final primary = dark
      ? const Color(0xFF93C5FD)
      : const Color(0xFF1D4ED8);

  final border = dark
      ? const Color(0xFF334155)
      : const Color(0xFFCBD5E1);

  final scheme = ColorScheme.fromSeed(
    seedColor: blue,
    brightness: brightness,
  ).copyWith(
    primary: primary,
    onPrimary: dark
        ? const Color(0xFF0F172A)
        : Colors.white,
    surface: surface,
    onSurface: foreground,
    onSurfaceVariant: secondaryText,
    primaryContainer: dark
        ? const Color(0xFF1E3A5F)
        : const Color(0xFFDBEAFE),
    onPrimaryContainer: primary,
    outline: border,
    outlineVariant: border,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: background,
    cardColor: surface,
    dividerColor: border,

    textTheme: base.textTheme.apply(
      bodyColor: foreground,
      displayColor: foreground,
    ),

    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: surface,
      foregroundColor: foreground,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      elevation: 0,
      height: 76,

      labelTextStyle:
          WidgetStateProperty.resolveWith<TextStyle>(
        (states) {
          final selected =
              states.contains(WidgetState.selected);

          return TextStyle(
            color: selected ? primary : secondaryText,
            fontSize: 12,
            fontWeight: selected
                ? FontWeight.w800
                : FontWeight.w500,
          );
        },
      ),

      iconTheme:
          WidgetStateProperty.resolveWith<IconThemeData>(
        (states) {
          final selected =
              states.contains(WidgetState.selected);

          return IconThemeData(
            color: selected ? primary : secondaryText,
            size: 25,
          );
        },
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: background,

      hintStyle: TextStyle(
        color: secondaryText,
        fontSize: 14,
      ),

      labelStyle: TextStyle(
        color: secondaryText,
      ),

      floatingLabelStyle: TextStyle(
        color: primary,
        fontWeight: FontWeight.w600,
      ),

      prefixIconColor: primary,
      suffixIconColor: secondaryText,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: border),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: primary,
          width: 2,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(0, 46),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: surface,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: primary,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      labelStyle: TextStyle(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
    ),

    iconTheme: IconThemeData(
      color: foreground,
    ),
  );
}

final newsTheme = buildNewsTheme(
  Brightness.light,
);

final newsDarkTheme = buildNewsTheme(
  Brightness.dark,
);

// NOTIFIKASI
void notice(BuildContext c, Object x) {
  final colors = Theme.of(c).colorScheme;

  ScaffoldMessenger.of(c).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.inverseSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      content: Text(
        '$x'.replaceFirst('Exception: ', ''),
        style: TextStyle(
          color: colors.onInverseSurface,
        ),
      ),
    ),
  );
}

// DIALOG KONFIRMASI
Future<bool> confirm(
  BuildContext c,
  String title,
  String text,
) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) {
        final colors = Theme.of(d).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            text,
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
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
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    ) ??
    false;

// GAMBAR BERITA
class NewsImage extends StatelessWidget {
  final String url;
  final double height;

  const NewsImage(
    this.url, {
    super.key,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget placeholder() {
      return Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.primaryContainer,
              colors.surface,
            ],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.newspaper_rounded,
            color: colors.primary,
            size: 45,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: url.isEmpty
          ? placeholder()
          : Image.network(
              url,
              width: double.infinity,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stack) {
                return placeholder();
              },
              loadingBuilder: (
                context,
                child,
                progress,
              ) {
                if (progress == null) return child;

                return Container(
                  height: height,
                  width: double.infinity,
                  color: colors.primaryContainer,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colors.primary,
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

List<String> parseArticleImages(Json article) {
  final raw = article['images'];
  if (raw is List) {
    final list = raw
        .map((e) => str(e).trim())
        .where((u) => u.isNotEmpty)
        .toList();
    if (list.isNotEmpty) return list;
  }

  final cover = str(article['image_url']).trim();
  return cover.isEmpty ? <String>[] : <String>[cover];
}

// SLIDER MULTI-GAMBAR BERITA
class ArticleImageSlider extends StatefulWidget {
  final List<String> images;
  final double height;
  final bool allowFullscreen;

  const ArticleImageSlider({
    super.key,
    required this.images,
    this.height = 280,
    this.allowFullscreen = true,
  });

  @override
  State<ArticleImageSlider> createState() =>
      _ArticleImageSliderState();
}

class _ArticleImageSliderState
    extends State<ArticleImageSlider> {
  late final PageController _controller = PageController();
  int _index = 0;

  List<String> get _items => widget.images
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  void didUpdateWidget(covariant ArticleImageSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = _items.length;
    if (count == 0) {
      _index = 0;
    } else if (_index >= count) {
      _index = count - 1;
      if (_controller.hasClients) {
        _controller.jumpToPage(_index);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page, int count) {
    if (page < 0 || page >= count || !_controller.hasClients) {
      return;
    }
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openFullscreen(
    BuildContext context,
    List<String> items,
    int initialIndex,
  ) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (_) => _FullscreenImageViewer(
        images: items,
        initialIndex: initialIndex,
      ),
    );
  }

  Widget _arrowButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.48),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        icon: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    if (items.isEmpty) {
      return NewsImage('', height: widget.height);
    }

    if (items.length == 1) {
      final image = NewsImage(
        items.first,
        height: widget.height,
      );

      if (!widget.allowFullscreen) return image;

      return GestureDetector(
        onTap: () => _openFullscreen(context, items, 0),
        child: image,
      );
    }

    final colors = Theme.of(context).colorScheme;
    final current = _index.clamp(0, items.length - 1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: items.length,
                  onPageChanged: (i) {
                    setState(() => _index = i);
                  },
                  itemBuilder: (context, i) {
                    final img = NewsImage(
                      items[i],
                      height: widget.height,
                    );

                    if (!widget.allowFullscreen) return img;

                    return GestureDetector(
                      onTap: () => _openFullscreen(
                        context,
                        items,
                        i,
                      ),
                      child: img,
                    );
                  },
                ),

                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          Colors.black.withValues(alpha: 0.58),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${current + 1} / ${items.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                if (current > 0)
                  Positioned(
                    left: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _arrowButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: 'Foto sebelumnya',
                        onPressed: () =>
                            _goTo(current - 1, items.length),
                      ),
                    ),
                  ),

                if (current < items.length - 1)
                  Positioned(
                    right: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _arrowButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: 'Foto berikutnya',
                        onPressed: () =>
                            _goTo(current + 1, items.length),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(items.length, (i) {
            final active = i == current;
            return GestureDetector(
              onTap: () => _goTo(i, items.length),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(
                  horizontal: 4,
                ),
                width: active ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active
                      ? colors.primary
                      : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _FullscreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _FullscreenImageViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_FullscreenImageViewer> createState() =>
      _FullscreenImageViewerState();
}

class _FullscreenImageViewerState
    extends State<_FullscreenImageViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (page < 0 ||
        page >= widget.images.length ||
        !_controller.hasClients) {
      return;
    }
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            onPageChanged: (i) {
              setState(() => _index = i);
            },
            itemBuilder: (context, i) {
              return InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: Image.network(
                    widget.images[i],
                    fit: BoxFit.contain,
                    errorBuilder: (_, error, stack) =>
                        const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white70,
                      size: 56,
                    ),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),

          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SafeArea(
              child: Row(
                children: [
                  if (widget.images.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black
                            .withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_index + 1} / ${widget.images.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Material(
                    color:
                        Colors.black.withValues(alpha: 0.6),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (widget.images.length > 1 && _index > 0)
            Positioned(
              left: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: Material(
                  color: Colors.black.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Foto sebelumnya',
                    onPressed: () => _goTo(_index - 1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),

          if (widget.images.length > 1 &&
              _index < widget.images.length - 1)
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: Material(
                  color: Colors.black.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Foto berikutnya',
                    onPressed: () => _goTo(_index + 1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// LABEL KATEGORI BERWARNA
class CategoryBadge extends StatelessWidget {
  final String name;
  final String? iconKey;

  const CategoryBadge(
    this.name, {
    super.key,
    this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    final color = categoryTextColor(context, name, iconKey);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            categoryIcon(name, iconKey),
            color: color,
            size: 15,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name.toUpperCase(),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// TAMPILAN ERROR
class LoadError extends StatelessWidget {
  final Object error;
  final VoidCallback retry;

  const LoadError(
    this.error,
    this.retry, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.cloud_off_rounded,
                color: colors.primary,
                size: 38,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Gagal Memuat Data',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '$error'.replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

// CARD BERITA
class NewsCard extends StatelessWidget {
  final Json article;
  final VoidCallback onTap;
  final bool featured;

  const NewsCard(
    this.article,
    this.onTap, {
    super.key,
    this.featured = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: dark ? 0 : 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      margin: const EdgeInsets.only(bottom: 16),
      color: colors.surface,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),

      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  NewsImage(
                    str(article['image_url']),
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
              info(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget info(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryBadge(
          str(article['category']),
          iconKey: str(article['category_icon']),
        ),

        const SizedBox(height: 12),

        Text(
          str(article['title']),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: featured ? 26 : 17,
            fontWeight: FontWeight.w800,
            height: 1.3,
            letterSpacing: -0.4,
          ),
        ),

        if (featured) ...[
          const SizedBox(height: 12),

          Text(
            str(article['content']),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 14,
              height: 1.7,
            ),
          ),
        ],

        const SizedBox(height: 14),

        Text(
          '${article['author']} • '
          '${formatIndonesianDate(article['created_at'])}',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 12),

        const Divider(),

        const SizedBox(height: 6),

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
                  size: 17,
                ),

                const SizedBox(width: 5),

                Text(
                  '${number(article['likes'])}',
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
                  Icons.chat_bubble_outline_rounded,
                  color: colors.primary,
                  size: 17,
                ),

                const SizedBox(width: 5),

                Text(
                  '${number(article['comment_count'])}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            Text(
              'Baca Berita',
              style: TextStyle(
                color: colors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),

            Icon(
              Icons.arrow_forward_rounded,
              color: colors.primary,
              size: 18,
            ),
          ],
        ),
      ],
    );
  }
}
