import 'package:flutter/material.dart';
import 'package:khadamati/core/theme/app_theme.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.value,
    this.max = 5,
    this.onChanged,
    this.size = 20,
  });

  final double value;
  final int max;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: List.generate(max, (index) {
        final active = index < value.round();
        return InkWell(
          onTap: onChanged == null ? null : () => onChanged!(index + 1),
          borderRadius: BorderRadius.circular(999),
          child: Icon(
            active ? Icons.star_rounded : Icons.star_border_rounded,
            size: size,
            color: active ? const Color(0xFFF59E0B) : DzColors.muted,
          ),
        );
      }),
    );
  }
}
