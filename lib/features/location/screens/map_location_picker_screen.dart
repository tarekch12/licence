import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/features/location/services/places_service.dart';

class MapLocationPickerScreen extends StatefulWidget {
  const MapLocationPickerScreen({
    super.key,
    this.initialQuery = '',
  });

  final String initialQuery;

  @override
  State<MapLocationPickerScreen> createState() => _MapLocationPickerScreenState();
}

class _MapLocationPickerScreenState extends State<MapLocationPickerScreen> {
  static const LatLng _defaultCenter = LatLng(28.0339, 1.6596);

  GoogleMapController? _mapController;
  LatLng _selectedLatLng = _defaultCenter;
  String _selectedAddress = '';
  bool _isResolving = false;
  bool _didMoveToInitialQuery = false;
  bool _hasSelectedPoint = false;

  String get _unresolvedPlaceMessage {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic
        ? 'تعذر تحديد اسم المكان هنا. جرب نقطة أخرى على الخريطة.'
        : 'Unable to detect a place name here. Try another spot on the map.';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didMoveToInitialQuery) {
      return;
    }
    _didMoveToInitialQuery = true;
    _moveToInitialQuery();
  }

  Future<void> _moveToInitialQuery() async {
    final query = widget.initialQuery.trim();
    if (query.isEmpty) {
      return;
    }

    final coordinates = await PlacesService.instance.geocodeQuery(query);
    if (!mounted || coordinates == null) {
      return;
    }

    final target = LatLng(coordinates.latitude, coordinates.longitude);
    setState(() {
      _selectedLatLng = target;
      _selectedAddress = query;
      _hasSelectedPoint = true;
    });
    await _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(target, 14),
    );
  }

  Future<void> _selectPoint(LatLng point) async {
    setState(() {
      _selectedLatLng = point;
      _hasSelectedPoint = true;
      _isResolving = true;
    });

    final languageCode = Localizations.localeOf(context).languageCode;
    final address = await PlacesService.instance.reverseGeocode(
      latitude: point.latitude,
      longitude: point.longitude,
      languageCode: languageCode,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedAddress = address ?? '';
      _isResolving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pickLocationOnMap),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedLatLng,
              zoom: 5.5,
            ),
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: _selectPoint,
            markers: {
              Marker(
                markerId: const MarkerId('selected-location'),
                position: _selectedLatLng,
              ),
            },
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x140F172A),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.tapMapToChooseLocation,
                    style: const TextStyle(
                      color: Color(0xFF475467),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.selectedPlace,
                    style: const TextStyle(
                      color: Color(0xFF101828),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isResolving
                        ? strings.locatingPlace
                        : (_selectedAddress.isEmpty
                            ? (_hasSelectedPoint
                                ? _unresolvedPlaceMessage
                                : strings.noPlaceSelectedYet)
                            : _selectedAddress),
                    style: const TextStyle(
                      color: Color(0xFF475467),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: FilledButton(
              onPressed: _isResolving || _selectedAddress.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_selectedAddress),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                strings.useSelectedPlace,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
