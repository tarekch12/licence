import 'package:flutter/material.dart';

class FieldPreviewTile extends StatelessWidget {
  const FieldPreviewTile({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
  });

  final String label;
  final String hint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F5EF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE7E1D8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: const Color(0xFF0F766E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF23333A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              hint,
              style: const TextStyle(
                color: Color(0xFF718087),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
