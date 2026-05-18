import 'dart:convert';

import 'package:geocoding/geocoding.dart' as geo;
import 'package:http/http.dart' as http;

class PlaceCoordinates {
  const PlaceCoordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class PlaceSuggestion {
  const PlaceSuggestion({required this.description, required this.placeId});

  final String description;
  final String placeId;
}

class PlacesService {
  PlacesService._();

  static final PlacesService instance = PlacesService._();

  static const String _apiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyAoanCcc_qxsJtuNhIpuNCE2Ja81kjVyS8',
  );

  bool get isConfigured => _apiKey.trim().isNotEmpty;

  String get apiKey => _apiKey;

  static const String unresolvedMapLocationFallback =
      'Selected location on map';

  String _placemarkToAddress(geo.Placemark placemark) {
    final parts = <String>[
      placemark.street?.trim() ?? '',
      placemark.subLocality?.trim() ?? '',
      placemark.locality?.trim() ?? '',
      placemark.administrativeArea?.trim() ?? '',
      placemark.country?.trim() ?? '',
    ].where((part) => part.isNotEmpty).toList(growable: false);

    return parts.toSet().join(', ').trim();
  }

  bool looksLikeCoordinates(String value) {
    final normalizedValue = value.trim();
    return RegExp(
      r'^-?\d+(\.\d+)?\s*,\s*-?\d+(\.\d+)?$',
    ).hasMatch(normalizedValue);
  }

  PlaceCoordinates? tryParseCoordinates(String value) {
    if (!looksLikeCoordinates(value)) {
      return null;
    }

    final parts = value.split(',');
    if (parts.length != 2) {
      return null;
    }

    final latitude = double.tryParse(parts[0].trim());
    final longitude = double.tryParse(parts[1].trim());
    if (latitude == null || longitude == null) {
      return null;
    }

    return PlaceCoordinates(latitude: latitude, longitude: longitude);
  }

  Future<List<PlaceSuggestion>> fetchSuggestions({
    required String query,
    required String languageCode,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2 || !isConfigured) {
      return const <PlaceSuggestion>[];
    }

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      <String, String>{
        'input': normalizedQuery,
        'types': 'geocode',
        'language': languageCode,
        'key': _apiKey,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return const <PlaceSuggestion>[];
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      return const <PlaceSuggestion>[];
    }

    final predictions = payload['predictions'];
    if (predictions is! List) {
      return const <PlaceSuggestion>[];
    }

    return predictions
        .whereType<Map>()
        .map(
          (item) => PlaceSuggestion(
            description: (item['description']?.toString() ?? '').trim(),
            placeId: (item['place_id']?.toString() ?? '').trim(),
          ),
        )
        .where((item) => item.description.isNotEmpty && item.placeId.isNotEmpty)
        .toList(growable: false);
  }

  Future<PlaceCoordinates?> geocodeQuery(String query) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return null;
    }

    try {
      final locations = await geo.locationFromAddress(normalizedQuery);
      if (locations.isNotEmpty) {
        final first = locations.first;
        return PlaceCoordinates(
          latitude: first.latitude,
          longitude: first.longitude,
        );
      }
    } catch (_) {}

    if (!isConfigured) {
      return null;
    }

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      <String, String>{'address': normalizedQuery, 'key': _apiKey},
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return null;
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      return null;
    }

    final results = payload['results'];
    if (results is! List || results.isEmpty) {
      return null;
    }

    final first = results.first;
    if (first is! Map) {
      return null;
    }

    final location = first['geometry']?['location'];
    if (location is! Map) {
      return null;
    }

    final lat = (location['lat'] as num?)?.toDouble();
    final lng = (location['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) {
      return null;
    }

    return PlaceCoordinates(latitude: lat, longitude: lng);
  }

  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) async {
    try {
      final placemarks = await geo.placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        final formatted = _placemarkToAddress(placemarks.first);
        if (formatted.isNotEmpty) {
          return formatted;
        }
      }
    } catch (_) {}

    if (!isConfigured) {
      return null;
    }

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      <String, String>{
        'latlng': '$latitude,$longitude',
        'language': languageCode,
        'key': _apiKey,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return null;
    }

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      return null;
    }

    final results = payload['results'];
    if (results is! List || results.isEmpty) {
      return null;
    }

    final first = results.first;
    if (first is! Map) {
      return null;
    }

    final formattedAddress = (first['formatted_address']?.toString() ?? '')
        .trim();
    return formattedAddress.isEmpty ? null : formattedAddress;
  }

  Future<String> resolveDisplayLocation({
    required String value,
    required String languageCode,
  }) async {
    final normalizedValue = value.trim();
    if (normalizedValue.isEmpty) {
      return '';
    }

    final coordinates = tryParseCoordinates(normalizedValue);
    if (coordinates == null) {
      return normalizedValue;
    }

    final address = await reverseGeocode(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
      languageCode: languageCode,
    );
    return (address ?? normalizedValue).trim();
  }

  Future<String> normalizeLocationForStorage({
    required String value,
    String languageCode = 'en',
  }) async {
    final normalizedValue = value.trim();
    if (normalizedValue.isEmpty) {
      return '';
    }

    final coordinates = tryParseCoordinates(normalizedValue);
    if (coordinates == null) {
      return normalizedValue;
    }

    final address = await reverseGeocode(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
      languageCode: languageCode,
    );
    return (address ?? '').trim();
  }
}
