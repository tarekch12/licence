import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DzColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF111827);
  static const Color accent = Color(0xFF0EA5E9);
  static const Color success = Color(0xFF22C55E);
  static const Color background = Color(0xFFF5F7FB);
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surface = Colors.white;
  static const Color surfaceDark = Color(0xFF111827);
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF273449);
  static const Color muted = Color(0xFF6B7280);
  static const Color mutedDark = Color(0xFF9CA3AF);
  static const Color text = Color(0xFF111827);
  static const Color textDark = Color(0xFFF3F4F6);
  static const Color softFill = Color(0xFFF8FAFC);
  static const Color softFillDark = Color(0xFF1E293B);
  static const Color danger = Color(0xFFEF4444);
}

ThemeData buildDzTheme({
  required Locale locale,
  Brightness brightness = Brightness.light,
}) {
  final isArabic = locale.languageCode == 'ar';
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: DzColors.primary,
    brightness: brightness,
  );
  final textColor = isDark ? DzColors.textDark : DzColors.text;
  final mutedColor = isDark ? DzColors.mutedDark : DzColors.muted;
  final backgroundColor = isDark ? DzColors.backgroundDark : DzColors.background;
  final borderColor = isDark ? DzColors.borderDark : DzColors.border;
  final softFillColor = isDark ? DzColors.softFillDark : DzColors.softFill;
  final baseTextTheme = const TextTheme(
    headlineMedium: TextStyle(
      color: Colors.white,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
    ),
    titleLarge: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(
      color: Colors.white,
      fontSize: 14,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      color: Colors.white70,
      fontSize: 13,
      height: 1.4,
    ),
  );
  final themedText = baseTextTheme.apply(
    bodyColor: textColor,
    displayColor: textColor,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: backgroundColor,
    canvasColor: backgroundColor,
    cardColor: isDark ? DzColors.surfaceDark : DzColors.surface,
    dividerColor: borderColor,
    colorScheme: scheme,
    textTheme: isArabic
        ? GoogleFonts.cairoTextTheme(themedText)
        : GoogleFonts.poppinsTextTheme(themedText),
    appBarTheme: AppBarTheme(
      backgroundColor: backgroundColor,
      foregroundColor: textColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: (isArabic
              ? GoogleFonts.cairo(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                )
              : GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                )),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DzColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor,
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide(color: borderColor),
      backgroundColor: softFillColor,
      selectedColor: const Color(0x1A2563EB),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: softFillColor,
      labelStyle: TextStyle(color: mutedColor),
      hintStyle: TextStyle(color: mutedColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: DzColors.primary, width: 1.4),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return isDark ? DzColors.textDark : Colors.white;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return DzColors.primary;
        }
        return isDark ? const Color(0xFF334155) : const Color(0xFFE2E7EE);
      }),
    ),
  );
}

class DzBackground extends StatelessWidget {
  const DzBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? DzColors.backgroundDark : DzColors.background,
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -30,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0x332563EB), Color(0x1122C55E)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 170,
            left: -90,
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0x2222C55E), Color(0x112563EB)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DzSurfaceCard extends StatelessWidget {
  const DzSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: (Theme.of(context).brightness == Brightness.dark
                ? DzColors.surfaceDark
                : DzColors.surface)
            .withOpacity(0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? DzColors.borderDark
              : DzColors.border,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
