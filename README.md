# Stronger Muscles

A Flutter shopping app for fitness and supplement products. The app includes product browsing, cart and checkout flows, orders, customer profiles and addresses, notifications, and customer support.

## Screenshots

![Home screen](assets/demo/1.png)
![Product screen](assets/demo/4.png)
![Shopping screen](assets/demo/3.png)
![Profile screen](assets/demo/5.png)

## Built with

- Flutter and Dart
- Riverpod for state management and dependency injection
- `go_router` for navigation
- Dio for HTTP requests
- Hive for local storage and cached data
- Firebase Core, Firebase Authentication, and Firebase Messaging
- `flutter_map`, Geolocator, and Geocoding for address location features

The code is organized by feature under `lib/features`, with shared services and components under `lib/core`.

## Requirements

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`
- A configured API server
- Firebase platform configuration for the platforms you intend to run

## Setup

1. Clone this repository and open its directory.
2. Install dependencies:

   ```sh
   flutter pub get
   ```

3. Create the `.env` file in the project root and set the API base URL:

   ```dotenv
   BASE_URL=https://your-api-host
   ```

   `BASE_URL` should be the server origin, without `/api/v1`; the app adds that path when building API requests. The current development fallback is configured in `lib/core/config/api_config.dart`.

4. Configure Firebase for Android and iOS using the platform configuration expected by the project.
5. Run the app:

   ```sh
   flutter run
   ```

## Useful commands

```sh
flutter analyze
flutter test
```

## Project layout

```text
lib/
├── core/       # Shared configuration, services, theme, and components
├── features/   # Feature modules and their presentation/domain/data layers
├── routes/     # App navigation
└── main.dart   # App initialization and root widget
```

## Configuration and release

The `.env` file is bundled as a Flutter asset for runtime configuration. Do not put passwords, private keys, or other secrets in it: values packaged with a client app can be extracted. Use HTTPS for production API traffic, and configure the Android application ID and release signing credentials before publishing.
