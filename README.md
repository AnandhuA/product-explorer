# Product Explorer

Product Explorer is a Flutter app for browsing the [DummyJSON product catalogue](https://dummyjson.com/docs/products). It saves the last successful catalogue and downloads product photos in the background so you can keep browsing offline.

## Features

- **Browse and search.** Find products by title, filter by category or favourites, and pull down to refresh the catalogue.
- **Product details.** Swipe through gallery photos and view pricing, ratings, stock, and specifications.
- **Bag and favourites.** Save favourites, manage bag quantities, and reopen the bag directly from a product already in it. Both lists persist locally.
- **Loading and recovery.** The catalogue uses a shimmer skeleton with a static fallback for reduced motion. Failed requests offer a retry.
- **Appearance.** Browse and Product Details share light, dark, and system appearance settings. Your selection persists between launches.

## Getting started

Use Flutter 3.50.1 or a compatible newer release with Dart 3.14 or later in the Dart 3 series. Install the tooling for your target platform. Android development requires the Android SDK and a compatible JDK. Apple targets require macOS and Xcode.

From the project root:

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

The app uses DummyJSON’s public `GET /products?limit=0` endpoint. No API key is required.

## Offline behaviour

The first load needs a connection. After a successful response, the app writes the catalogue to Hive and downloads thumbnails and gallery photos in the background. Previously saved catalogue data is shown immediately on later launches while the app checks for updates.

| Situation | What the app shows |
| --- | --- |
| A refresh succeeds | Browse updates to the new catalogue and the app downloads missing photos. |
| A refresh fails with a saved catalogue | Saved products stay visible, with a **Retry** action. |
| The first load fails before anything has been saved | The catalogue error screen offers **Retry**. |
| A photo is unavailable offline | The app shows a placeholder. A later successful refresh retries missing downloads. |

Hive supplies previously downloaded photos offline, including on web. Cached Network Image handles online image rendering. Bag quantities, favourites, and appearance settings are stored separately in SharedPreferences.

## Architecture

| Path | Responsibility |
| --- | --- |
| [lib/main.dart](lib/main.dart) | App initialization, dependency wiring, and appearance configuration |
| [lib/models/](lib/models/) | Product data and JSON serialization |
| [lib/repositories/](lib/repositories/) | Dio requests, catalogue validation, Hive storage, photo downloads, and preference writes |
| [lib/notifiers/](lib/notifiers/) | Shared bag and favourites state using Flutter’s `ChangeNotifier` |
| [lib/screens/](lib/screens/) and [lib/widgets/](lib/widgets/) | Catalogue, product details, bag, navigation, and reusable UI components |
| [lib/theme/](lib/theme/) and [lib/utils/](lib/utils/) | Colour palettes, typography, shared dimensions, UI strings, and formatters |

## Development checks

```sh
flutter analyze
flutter test
```

Tests use Dio fixtures, injected catalogue data, and temporary Hive databases. They cover response validation, offline recovery, photo download notifications, pull-to-refresh, and restoration of bag, favourites, and appearance settings.

## Build

| Target | Command | Output |
| --- | --- | --- |
| Android debug | `flutter build apk --debug` | `build/app/outputs/flutter-apk/app-debug.apk` |
| Web | `flutter build web` | `build/web/` |
| Windows release | `flutter build windows --release` | `build/windows/x64/runner/Release/` |

Before distributing a release, configure your production app identifiers and signing. The Android release configuration currently uses debug signing.
