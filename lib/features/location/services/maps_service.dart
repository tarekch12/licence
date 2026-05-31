import 'package:url_launcher/url_launcher.dart';

class MapsService {
  MapsService._();

  static final MapsService instance = MapsService._();

  Future<bool> openLocation(String value) async {
    final normalizedValue = value.trim();
    final query = normalizedValue.isEmpty ? 'Algeria' : normalizedValue;

    final candidates = <Uri>[
      Uri.parse('geo:0,0?q=${Uri.encodeComponent(query)}'),
      Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
      ),
    ];

    for (final candidate in candidates) {
      final opened = await launchUrl(
        candidate,
        mode: LaunchMode.externalApplication,
      );
      if (opened) {
        return true;
      }
    }

    return false;
  }
}
