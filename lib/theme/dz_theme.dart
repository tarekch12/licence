import 'package:flutter/material.dart';

class DzColors {
  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color accent = Color(0xFF8B5CF6);
  static const Color success = Color(0xFF22C55E);
  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE6EAF2);
  static const Color muted = Color(0xFF6B7280);
  static const Color text = Color(0xFF1A1A1A);
  static const Color softFill = Color(0xFFF2F5FB);
  static const Color danger = Color(0xFFEF4444);
}

class DzGradients {
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      DzColors.primary,
      DzColors.accent,
    ],
  );

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2563EB),
      Color(0xFF5B5CE6),
      Color(0xFF8B5CF6),
    ],
  );

  static const LinearGradient soft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x143B82F6),
      Color(0x148B5CF6),
    ],
  );
}

class DzShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x120C1B33),
      blurRadius: 28,
      offset: Offset(0, 14),
    ),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x180C1B33),
      blurRadius: 32,
      offset: Offset(0, 18),
    ),
  ];
}

ThemeData buildDzTheme() {
  const textTheme = TextTheme(
    headlineMedium: TextStyle(
      color: DzColors.text,
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 1.05,
      letterSpacing: -0.7,
    ),
    headlineSmall: TextStyle(
      color: DzColors.text,
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.12,
      letterSpacing: -0.4,
    ),
    titleLarge: TextStyle(
      color: DzColors.text,
      fontSize: 20,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    titleMedium: TextStyle(
      color: DzColors.text,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.28,
    ),
    bodyLarge: TextStyle(
      color: DzColors.text,
      fontSize: 14,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      color: DzColors.muted,
      fontSize: 13,
      height: 1.45,
    ),
    labelLarge: TextStyle(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
    ),
  );
  final scheme = ColorScheme.fromSeed(
    seedColor: DzColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: DzColors.primary,
    secondary: DzColors.accent,
    surface: DzColors.surface,
    onSurface: DzColors.text,
    outline: DzColors.border,
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: DzColors.background,
    colorScheme: scheme,
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: DzColors.text),
      titleTextStyle: TextStyle(
        color: DzColors.text,
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DzColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: textTheme.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DzColors.text,
        minimumSize: const Size(double.infinity, 56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        side: const BorderSide(color: DzColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DzColors.primaryDark,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide.none,
      backgroundColor: DzColors.softFill,
      selectedColor: const Color(0x163B82F6),
      labelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: DzColors.text,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DzColors.softFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      hintStyle: const TextStyle(
        color: DzColors.muted,
        fontSize: 13,
      ),
      labelStyle: const TextStyle(
        color: DzColors.muted,
        fontWeight: FontWeight.w600,
      ),
      prefixIconColor: DzColors.primaryDark,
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
        borderSide: const BorderSide(color: DzColors.primary, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DzColors.text,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dividerColor: DzColors.border,
  );
}

class DzBackground extends StatelessWidget {
  const DzBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: DzColors.background,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF8FAFF),
            DzColors.background,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            right: -40,
            child: _GlowOrb(
              size: 260,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0x333B82F6), Color(0x118B5CF6)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: -90,
            child: _GlowOrb(
              size: 210,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0x1C60A5FA), Color(0x128B5CF6)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            right: -10,
            child: _GlowOrb(
              size: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0x143B82F6), Color(0x108B5CF6)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.decoration,
  });

  final double size;
  final Decoration decoration;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: decoration,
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
    this.borderRadius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: DzColors.surface.withOpacity(0.96),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: DzColors.border),
        boxShadow: DzShadows.card,
      ),
      child: child,
    );
  }
}
