# 🌍 Wander — Nearby Explorer

A cross-platform **Flutter** app that discovers nearby places — tours,
restaurants, cafes, pubs, hotels, resorts, guesthouses, fuel stations,
hospitals, ATMs and more — using the device GPS, Google Maps and the
**Google Places API (New)**. No backend required.

Built from the "Wander Travel App" design: forest-green & ember palette,
Instrument Serif + Manrope type, map-first explore screen with a draggable
results sheet.

## Screens

| Screen | What it does |
| --- | --- |
| Splash | Branding while GPS + permission flow resolves |
| Permission | Friendly location ask; adapts when services are off or access is permanently denied |
| Explore | Google Map with clustered category pins, search bar, filter chips, draggable "places nearby" sheet sorted by distance, live location updates |
| Place Detail | Photo gallery, rating, reviews, opening hours, call / website / share, one-tap directions (Google Maps, or Apple/Google chooser on iOS) |
| Search | Keyword search with category, open-now, top-rated, price and radius filters (server-side where the API supports it, debounced) |
| Saved | Hearted places persisted locally — no account needed |
| Settings | Light / Dark / System theme, default radius (1–50 km), km ↔ miles |

## Setup

### 1. Get a Google Maps Platform key

In [Google Cloud Console](https://console.cloud.google.com/), create a key
and enable:

- **Maps SDK for Android**
- **Maps SDK for iOS**
- **Places API (New)**

### 2. Provide the key

**Android + Dart** are covered by a single flag (Gradle decodes the
dart-define and injects it into the manifest):

```bash
flutter run --dart-define=MAPS_API_KEY=YOUR_KEY
```

For Android you can alternatively put `MAPS_API_KEY=YOUR_KEY` in
`android/local.properties` or export it as an environment variable.

**iOS native map** additionally reads the key from a git-ignored xcconfig.
Put it in `ios/Flutter/Secrets.xcconfig`:

```
MAPS_API_KEY=YOUR_KEY
```

### 3. Run

```bash
flutter pub get
flutter run --dart-define=MAPS_API_KEY=YOUR_KEY
```

Tests and static analysis:

```bash
flutter test
flutter analyze
```

## Architecture

```
lib/
├── main.dart                 # bootstrap: SharedPreferences + ProviderScope
├── app.dart                  # MaterialApp, themes, theme mode
├── core/
│   ├── config/app_config.dart      # --dart-define plumbing
│   ├── theme/                      # palette, ThemeExtension, serif helper
│   └── utils/                      # distance formatting, external launchers
├── data/
│   ├── models/                     # Place, PlaceCategory, PlaceReview
│   └── services/
│       ├── places_api.dart         # dio client for Places API (New)
│       └── location_service.dart   # geolocator wrapper
├── state/                    # Riverpod controllers
│   ├── startup_controller.dart     # GPS/permission cold-start flow
│   ├── explore_controller.dart     # nearby fetch + movement-aware refresh
│   ├── search_controller.dart      # debounced filtered search
│   ├── favorites_controller.dart   # persisted hearts
│   └── settings_controller.dart    # theme / radius / units
└── ui/
    ├── screens/               # splash, permission, shell, explore, detail…
    ├── widgets/               # place card, chips, buttons, empty states
    └── map/map_styles.dart    # cream & forest map styles
```

### Performance notes

- **Field masks** keep Places responses (and billing) lean; list requests
  fetch only what the cards render.
- Small movements (< 1 km) only re-sort distances locally; the API is hit
  again only after real relocation, category/radius changes, or search.
- Search input is **debounced (400 ms)** via Riverpod's provider lifecycle.
- List thumbnails decode at display size (`cacheWidth`), so long lists stay
  memory-flat; markers are **clustered** natively.
- Granular `select`/family providers keep rebuilds surgical (a heart toggle
  rebuilds one button, not the list).

## Stack

Flutter · Riverpod · google_maps_flutter · geolocator · dio · url_launcher ·
shared_preferences · share_plus · google_fonts

## License

MIT
