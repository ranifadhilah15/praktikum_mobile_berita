
import 'package:flutter/material.dart';
import 'api.dart';

const ink = Color(0xFF0F172A);
const blue = Color(0xFF2563EB);
const paper = Color(0xFFF0F5FC);

// WARNA SETIAP KATEGORI
Color categoryColor(String name) {
  final category = name.toLowerCase().trim();

  switch (category) {
    case 'teknologi':
      return const Color(0xFF4F46E5);
    case 'pendidikan':
      return const Color(0xFF0E7490);
    case 'kesehatan':
      return const Color(0xFF047857);
    case 'olahraga':
      return const Color(0xFFC2410C);
    case 'bisnis dan ekonomi':
      return const Color(0xFFB45309);
    case 'gaya hidup':
      return const Color(0xFFBE185D);
    default:
      return blue;
  }
}

// IKON SETIAP KATEGORI
IconData categoryIcon(String name) {
  switch (name.toLowerCase().trim()) {
    case 'teknologi':
      return Icons.memory_rounded;
    case 'pendidikan':
      return Icons.school_rounded;
    case 'kesehatan':
      return Icons.favorite_rounded;
    case 'olahraga':
      return Icons.emoji_events_rounded;
    case 'bisnis dan ekonomi':
      return Icons.trending_up_rounded;
    case 'gaya hidup':
      return Icons.auto_awesome_rounded;
    default:
      return Icons.grid_view_rounded;
  }
}

// WARNA LABEL KATEGORI
Color categoryTextColor(
  BuildContext context,
  String name,
) {
  final dark =
      Theme.of(context).brightness == Brightness.dark;

  final color = categoryColor(name);

  return dark
      ? Color.lerp(color, Colors.white, 0.65)!
      : color;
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

// LABEL KATEGORI BERWARNA
class CategoryBadge extends StatelessWidget {
  final String name;

  const CategoryBadge(
    this.name, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final color = categoryTextColor(context, name);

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
            categoryIcon(name),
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
          child: featured
              ? Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        NewsImage(
                          str(article['image_url']),
                          height: 240,
                        ),

                        Positioned(
                          top: 13,
                          left: 13,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: blue,
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize:
                                  MainAxisSize.min,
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
                                    fontWeight:
                                        FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    info(context),
                  ],
                )
              : Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 105,
                      child: NewsImage(
                        str(article['image_url']),
                        height: 125,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: info(context),
                    ),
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
          '${str(article['created_at']).split(' ').first}',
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
