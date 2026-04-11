import 'package:flutter/material.dart';
import 'package:licence/theme/dz_theme.dart';

class ApplyButton extends StatelessWidget {
  const ApplyButton({
    super.key,
    required this.isApplied,
    required this.onPressed,
  });

  final bool isApplied;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      child: FilledButton(
        onPressed: isApplied ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: isApplied ? DzColors.success : DzColors.primaryDark,
        ),
        child: Text(isApplied ? 'Applied' : 'Apply'),
      ),
    );
  }
}
