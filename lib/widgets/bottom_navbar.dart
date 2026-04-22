import 'package:flutter/material.dart';
import 'package:licence/theme/dz_theme.dart';

class BottomNavbarItem {
  const BottomNavbarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class BottomNavbar extends StatefulWidget {
  const BottomNavbar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.onCurrentItemDoubleTap,
  });

  final List<BottomNavbarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final ValueChanged<int>? onCurrentItemDoubleTap;

  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  DateTime? _lastTapTime;

  void _handleTap(int index) {
    final now = DateTime.now();
    final isCurrent = index == widget.currentIndex;
    final isDoubleTap = isCurrent &&
        _lastTapTime != null &&
        now.difference(_lastTapTime!) < const Duration(milliseconds: 320);

    _lastTapTime = now;

    if (isDoubleTap) {
      widget.onCurrentItemDoubleTap?.call(index);
      return;
    }

    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.98),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: DzColors.border),
          boxShadow: DzShadows.floating,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(widget.items.length, (index) {
            final item = widget.items[index];
            final isSelected = index == widget.currentIndex;

            return Expanded(
              child: InkWell(
                onTap: () => _handleTap(index),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: isSelected ? DzGradients.soft : null,
                    color: isSelected ? null : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: isSelected ? DzGradients.primary : null,
                          color: isSelected ? null : DzColors.softFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          color: isSelected ? Colors.white : DzColors.muted,
                          size: 19,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        Icons.circle,
                        size: isSelected ? 6 : 0,
                        color: isSelected ? DzColors.primaryDark : Colors.transparent,
                      ),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? DzColors.primaryDark : DzColors.muted,
                        ),
                        child: Text(
                          item.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
