import 'package:flutter/material.dart';
import 'package:licence/theme/dz_theme.dart';

class TypeOptionCard extends StatelessWidget {
  const TypeOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: selected ? DzGradients.soft : null,
          color: selected ? null : Colors.white,
          border: Border.all(
            color: selected ? DzColors.primary : DzColors.border,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: DzShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: DzGradients.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    color: DzColors.primary,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onTap,
              child: Text(selected ? 'Selected' : 'Select'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor:
                    selected ? DzColors.primaryDark : DzColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
