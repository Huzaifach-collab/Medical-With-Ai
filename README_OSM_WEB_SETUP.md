# Dr AI - OpenStreetMap + Web Compatibility Notes

## What was changed
- Replaced Google Maps rendering with `flutter_map` + OpenStreetMap tiles.
- Replaced Google Places suggestions with Nominatim.
- Replaced Google Directions with OSRM.
- Replaced Google Nearby Hospitals with Overpass API.
- Added a basic `web/` folder so the Flutter project can target web.
- Added a safe `.env` file so missing env variables do not crash startup.
- Removed the `path_provider` dependency from chat history initialization on web.
- Added a web-safe NFC screen placeholder so the app can compile on web.

## Commands to run locally
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

For Android:
```bash
flutter clean
flutter pub get
flutter run -d android
```

## Important
The map feature is migrated to OpenStreetMap-based services.
Some original non-map backend URLs were not present in the uploaded project, so `.env` contains safe placeholders for those.
If you have your own production endpoints for chat, medical records, or daily tips, replace them in `.env`.
