# Product Explorer

Product Explorer is a Flutter app for browsing the [DummyJSON products catalogue](https://dummyjson.com/docs/products). Select a product to browse its images and see its description, price, discount, rating, brand, stock, and fulfilment details.

## Screenshots

| Product listing | Product details |
| --- | --- |
| ![Product listing](screenshots/catalogue.png) | ![Product details](screenshots/details.png) |

Screenshots show the running Flutter app at a 412 × 860 mobile viewport in Chrome.

## Run locally

Use Flutter 3.50.1 with Dart 3.14, or a compatible newer version. For Android, install the Android SDK and a supported JDK, and connect a device or start an emulator. For iOS, use macOS with Xcode and an iOS simulator. An internet connection is needed to load live products and images.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

Build a debug Android APK with `flutter build apk --debug`. The output is under `build/app/outputs/flutter-apk/`.

## Tests

```sh
flutter analyze
flutter test
```

The repository tests use a mock HTTP client and local fixtures. Widget tests use an injected loader to verify loading, empty and error states, retry, navigation, and gallery paging. The tests make no live API or image requests.

## Architecture

- `lib/model/product.dart` converts API data into a typed product and keeps catalogue display formatting in one place.
- `lib/repository/product_repository.dart` requests the complete catalogue from `GET /products?limit=0` using an injectable HTTP client. It decodes UTF-8 JSON and surfaces HTTP, timeout, and parsing failures.
- `lib/screens/catalogue_screen.dart` renders the catalogue request state and passes the selected product to the detail route. The detail route uses the existing product data.
- `lib/screens/product_screen.dart` renders the gallery and specifications. `lib/widgets/product_widgets.dart` shares image placeholders and rating presentation across the screens.
