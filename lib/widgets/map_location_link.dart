import 'package:flutter/material.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/services/maps_service.dart';

class MapLocationLink extends StatelessWidget {
  const MapLocationLink({
    super.key,
    required this.location,
    this.icon = Icons.location_on_outlined,
    this.iconColor,
    this.textStyle,
    this.padding = EdgeInsets.zero,
    this.borderRadius,
    this.mainAxisSize = MainAxisSize.min,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String location;
  final IconData? icon;
  final Color? iconColor;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final MainAxisSize mainAxisSize;
  final int maxLines;
  final TextOverflow overflow;

  Future<void> _openMap(BuildContext context) async {
    final opened = await MapsService.instance.openLocation(location);
    if (!context.mounted || opened) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(appStringsOf(context).unableOpenMapsNow)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final normalizedLocation = location.trim();
    if (normalizedLocation.isEmpty) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openMap(context),
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: mainAxisSize,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: iconColor ?? const Color(0xFF7A8395),
                ),
                const SizedBox(width: 4),
              ],
              if (mainAxisSize == MainAxisSize.max)
                Expanded(
                  child: Text(
                    normalizedLocation,
                    maxLines: maxLines,
                    overflow: overflow,
                    style:
                        textStyle ??
                        const TextStyle(
                          color: Color(0xFF7A8395),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                )
              else
                Text(
                  normalizedLocation,
                  maxLines: maxLines,
                  overflow: overflow,
                  style:
                      textStyle ??
                      const TextStyle(
                        color: Color(0xFF7A8395),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
