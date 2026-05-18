import 'dart:async';

import 'package:flutter/material.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/screens/map_location_picker_screen.dart';
import 'package:licence/services/places_service.dart';

class LocationAutocompleteField extends StatefulWidget {
  const LocationAutocompleteField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.icon = Icons.location_on_outlined,
    this.showLabel = true,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool showLabel;

  @override
  State<LocationAutocompleteField> createState() =>
      _LocationAutocompleteFieldState();
}

class _LocationAutocompleteFieldState extends State<LocationAutocompleteField> {
  Timer? _debounce;
  List<PlaceSuggestion> _suggestions = const <PlaceSuggestion>[];
  bool _isLoading = false;
  bool _isResolvingStoredLocation = false;

  String get _unresolvedPlaceMessage {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic
        ? 'تعذر تحديد اسم المكان هنا. جرب نقطة أخرى على الخريطة.'
        : 'Unable to detect a place name here. Try another spot on the map.';
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleTextChange);
    _resolveStoredLocation();
  }

  @override
  void didUpdateWidget(covariant LocationAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChange);
      widget.controller.addListener(_handleTextChange);
      _resolveStoredLocation();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.controller.removeListener(_handleTextChange);
    super.dispose();
  }

  void _handleTextChange() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _loadSuggestions);
  }

  Future<void> _resolveStoredLocation() async {
    final currentValue = widget.controller.text.trim();
    if (!PlacesService.instance.looksLikeCoordinates(currentValue) ||
        _isResolvingStoredLocation) {
      return;
    }

    _isResolvingStoredLocation = true;
    final resolved = await PlacesService.instance.resolveDisplayLocation(
      value: currentValue,
      languageCode: Localizations.localeOf(context).languageCode,
    );

    if (!mounted) {
      return;
    }

    if (resolved.isNotEmpty && resolved != currentValue) {
      widget.controller.value = TextEditingValue(
        text: resolved,
        selection: TextSelection.collapsed(offset: resolved.length),
      );
    }
    _isResolvingStoredLocation = false;
  }

  Future<void> _loadSuggestions() async {
    final query = widget.controller.text.trim();
    if (query.length < 2) {
      if (mounted) {
        setState(() {
          _suggestions = const <PlaceSuggestion>[];
          _isLoading = false;
        });
      }
      return;
    }

    if (!PlacesService.instance.isConfigured) {
      if (mounted) {
        setState(() {
          _suggestions = const <PlaceSuggestion>[];
          _isLoading = false;
        });
      }
      return;
    }

    setState(() => _isLoading = true);

    final languageCode = Localizations.localeOf(context).languageCode;
    final currentQuery = widget.controller.text.trim();
    final results = await PlacesService.instance.fetchSuggestions(
      query: query,
      languageCode: languageCode,
    );

    if (!mounted || currentQuery != widget.controller.text.trim()) {
      return;
    }

    setState(() {
      _suggestions = results;
      _isLoading = false;
    });
  }

  Future<void> _openMaps() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => MapLocationPickerScreen(
          initialQuery: widget.controller.text,
        ),
      ),
    );

    if (!mounted || result == null || result.trim().isEmpty) {
      return;
    }
    final normalizedResult = result.trim();
    if (PlacesService.instance.looksLikeCoordinates(normalizedResult)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_unresolvedPlaceMessage),
          ),
        );
      return;
    }
    final resolvedResult = await PlacesService.instance.resolveDisplayLocation(
      value: normalizedResult,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    final displayValue = resolvedResult.isEmpty ? normalizedResult : resolvedResult;
    widget.controller.value = TextEditingValue(
      text: displayValue,
      selection: TextSelection.collapsed(offset: displayValue.length),
    );
    setState(() => _suggestions = const <PlaceSuggestion>[]);
  }

  void _selectSuggestion(PlaceSuggestion suggestion) {
    widget.controller.value = TextEditingValue(
      text: suggestion.description,
      selection: TextSelection.collapsed(
        offset: suggestion.description.length,
      ),
    );
    setState(() => _suggestions = const <PlaceSuggestion>[]);
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showLabel) ...[
          Text(
            widget.label,
            style: const TextStyle(
              color: Color(0xFF222835),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: widget.controller,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: Icon(
              widget.icon,
              color: const Color(0xFF7D8595),
              size: 22,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                Tooltip(
                  message: strings.openInMaps,
                  child: IconButton(
                    onPressed: _openMaps,
                    icon: const Icon(
                      Icons.map_outlined,
                      color: Color(0xFF175BEA),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            filled: true,
            fillColor: const Color(0xFFF3F6FB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: Color(0xFF175BEA),
                width: 1.4,
              ),
            ),
            hintStyle: const TextStyle(
              color: Color(0xFF9CA5B4),
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _suggestions.isEmpty
              ? strings.typeLocationToSeeSuggestions
              : strings.tapSuggestionToFillLocation,
          style: const TextStyle(
            color: Color(0xFF7A8395),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.openMapsExternallyHint,
          style: const TextStyle(
            color: Color(0xFF98A2B3),
            fontSize: 11,
          ),
        ),
        if (!PlacesService.instance.isConfigured &&
            widget.controller.text.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            strings.googleMapsApiKeyRequired,
            style: const TextStyle(
              color: Color(0xFF7A8395),
              fontSize: 12,
            ),
          ),
        ],
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE3E8F2)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x120F172A),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _suggestions.length + 1,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xFFF0F3F8)),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      strings.suggestedPlaces,
                      style: const TextStyle(
                        color: Color(0xFF667085),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }
                final suggestion = _suggestions[index - 1];
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFF175BEA),
                  ),
                  title: Text(
                    suggestion.description,
                    style: const TextStyle(
                      color: Color(0xFF171C23),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () => _selectSuggestion(suggestion),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
