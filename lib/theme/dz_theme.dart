import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DzColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF111827);
  static const Color accent = Color(0xFF0EA5E9);
  static const Color success = Color(0xFF22C55E);
  static const Color background = Color(0xFFF5F7FB);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE5E7EB);
  static const Color muted = Color(0xFF6B7280);
  static const Color text = Color(0xFF111827);
  static const Color softFill = Color(0xFFF8FAFC);
  static const Color danger = Color(0xFFEF4444);
}

ThemeData buildDzTheme({required Locale locale}) {
  final isArabic = locale.languageCode == 'ar';
  final scheme = ColorScheme.fromSeed(
    seedColor: DzColors.primary,
    brightness: Brightness.light,
  );
  final baseTextTheme = const TextTheme(
    headlineMedium: TextStyle(
      color: DzColors.text,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
    ),
    titleLarge: TextStyle(
      color: DzColors.text,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      color: DzColors.text,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(
      color: DzColors.text,
      fontSize: 14,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      color: DzColors.muted,
      fontSize: 13,
      height: 1.4,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: DzColors.background,
    colorScheme: scheme,
    textTheme: isArabic
        ? GoogleFonts.cairoTextTheme(baseTextTheme)
        : GoogleFonts.poppinsTextTheme(baseTextTheme),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DzColors.primaryDark,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: const BorderSide(color: DzColors.border),
      backgroundColor: DzColors.softFill,
      selectedColor: const Color(0x1A2563EB),
      labelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: DzColors.text,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DzColors.softFill,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: DzColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: DzColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: DzColors.primary, width: 1.4),
      ),
    ),
  );
}

class DzBackground extends StatelessWidget {
  const DzBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DzColors.background,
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
        color: DzColors.surface.withOpacity(0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DzColors.border),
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
