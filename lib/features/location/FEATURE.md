# Location Feature

## Purpose

Owns address autocomplete, map picking, place lookup, geocoding, and opening map
links.

## Folders

- `screens`: full map picker screen.
- `services`: places, geocoding, and map link launching.
- `widgets`: reusable address input and map link UI.

## Main Flow

1. A profile or post screen renders `LocationAutocompleteField`.
2. The widget asks `PlacesService` for suggestions or coordinate details.
3. The user can open `MapLocationPickerScreen` for precise coordinates.
4. Saved address and coordinates are passed back to the owning feature.
5. `MapLocationLink` can display and open the stored location.

## Depends On

- `core/providers/language_providers.dart` for translated labels.
- `google_maps_flutter`, `geocoding`, `http`, and `url_launcher` packages.
