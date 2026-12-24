# Product Explorer

Product Explorer is a Flutter app for browsing the [DummyJSON products catalogue](https://dummyjson.com/docs/products). Search and filter products, view details and images, and save favourites or bag quantities on this device.

## Screenshots

| Product listing | Product details |
| --- | --- |
| ![Product listing](screenshots/catalogue.png) | ![Product details](screenshots/details.png) |

The screenshots show an earlier layout at a 412 × 860 mobile viewport.

## Run locally

Use Flutter 3.50.1 with Dart 3.14, or a compatible newer version. For Android, install the Android SDK and a supported JDK, and connect a device or start an emulator. For iOS, use macOS with Xcode and an iOS simulator. The first catalogue load needs an internet connection. Later launches can show the last catalogue saved in Hive while the app checks for updates.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

Build a debug Android APK with `flutter build apk --debug`. The output is under `build/app/outputs/flutter-apk/`.

## Offline browsing

After a successful catalogue load, Product Explorer saves the catalogue in Hive and downloads thumbnails and gallery photos in the background using Dio. Browse and Product Details can use saved data and photos offline. Cached Network Image handles online image rendering. Hive supplies previously downloaded photos offline, including on web. If a photo cannot be loaded, its placeholder stays visible. A later successful refresh retries missing downloads while reusing photos already on the device.

## Tests

```sh
flutter analyze
flutter test
```

Repository tests use a mock HTTP client. Widget tests inject catalogue data and cover loading, retry, navigation, gallery transitions, narrow screens with enlarged text, and restoration of bag, favourites, and appearance. Preference tests cover write ordering and plugin failure.

## Architecture

- `lib/main.dart` initializes preferences, owns the HTTP client, and configures the app theme.
- `lib/models/` defines the product data returned by the catalogue.
- `lib/repositories/` handles Dio requests, response validation, Hive storage, and ordered preference writes.
- `lib/notifiers/` holds the shared bag and favourites in Flutter's `ChangeNotifier`. Existing preference keys retain saved data across updates.
- `lib/screens/` and `lib/widgets/` handle presentation, navigation, the product gallery, and the bag sheet.
- `lib/theme/` owns the light and dark palettes. `lib/utils/` contains shared sizes, strings, constants, and formatters.

## Release setup

The Android release Gradle configuration uses debug signing for local development. Configure your own app identifiers and release signing before distribution. Use macOS with Xcode to build and test the Apple targets.
