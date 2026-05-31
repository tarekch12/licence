import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/core/providers/language_providers.dart';

class LanguageToggleButton extends ConsumerWidget {
  const LanguageToggleButton({
    super.key,
    this.onDarkBackground = false,
  });

  final bool onDarkBackground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(appLanguageProvider);
    final backgroundColor = onDarkBackground
        ? const Color(0x26FFFFFF)
        : const Color(0xFFF2F5FA);
    final borderColor = onDarkBackground
        ? const Color(0x33FFFFFF)
        : const Color(0xFFD7E1F0);
    final selectedBackground = onDarkBackground
        ? Colors.white
        : const Color(0xFF1B66F2);
    final selectedTextColor = onDarkBackground
        ? const Color(0xFF1B66F2)
        : Colors.white;
    final unselectedTextColor = onDarkBackground
        ? Colors.white
        : const Color(0xFF5A6173);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AppLanguage.values.map((language) {
          final selected = language == currentLanguage;
          final label = language == AppLanguage.english ? 'EN' : 'عربي';

          return GestureDetector(
            onTap: () {
              ref.read(appLanguageProvider.notifier).setLanguage(language);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? selectedBackground : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? selectedTextColor : unselectedTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
