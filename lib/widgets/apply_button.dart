import 'package:flutter/material.dart';

class ApplyButton extends StatelessWidget {
  const ApplyButton({
    super.key,
    required this.isApplied,
    required this.onTap,
  });

  final bool isApplied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: isApplied ? null : onTap,
      icon: Icon(isApplied ? Icons.check_circle_outline : Icons.work_outline_rounded),
      label: Text(isApplied ? 'Applied' : 'Apply'),
    );
  }
}
