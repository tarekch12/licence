import 'package:flutter/material.dart';
import 'package:licence/theme/dz_theme.dart';

enum ProfileTabType { posts, saved, reviews }

class ProfileTabs extends StatelessWidget {
  const ProfileTabs({
    super.key,
    required this.currentTab,
    required this.onChanged,
    required this.isEmployer,
  });

  final ProfileTabType currentTab;
  final ValueChanged<ProfileTabType> onChanged;
  final bool isEmployer;

  @override
  Widget build(BuildContext context) {
    final tabs = <(ProfileTabType, IconData, String)>[
      if (isEmployer) (ProfileTabType.posts, Icons.dashboard_customize_outlined, 'Posts'),
      (ProfileTabType.saved, Icons.bookmark_border_rounded, 'Saved'),
      (ProfileTabType.reviews, Icons.star_border_rounded, 'Reviews'),
    ];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DzColors.border),
      ),
      child: Row(
        children: tabs.map((tab) {
          final selected = currentTab == tab.$1;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(tab.$1),
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? const Color(0x142563EB) : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.$2,
                      color: selected ? DzColors.primary : DzColors.muted,
                      size: 20,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tab.$3,
                      style: TextStyle(
                        color: selected ? DzColors.primary : DzColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
