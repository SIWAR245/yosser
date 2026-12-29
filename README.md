# Yosser – Agricultural Platform

Yosser is a Flutter-based agricultural platform designed to connect users with agricultural products and services through a simple mobile application.

The application allows users to browse products, explore categories, manage orders, and access different platform services.

## Features

- Browse agricultural products and categories.
- View product details.
- Manage shopping cart and orders.
- Generate invoices.
- Simulate payments.
- Access messaging and contacts.
- Publish products.
- Manage user profiles and favorites.

## Technologies Used

- **Mobile Framework:** Flutter, Dart
- **Backend & Database:** Firebase, Cloud Firestore
- **State Management:** Provider
- **Networking:** HTTP
- **Location Services:** Geolocator, Geocoding

## Getting Started

### Prerequisites

Before installing the project, make sure you have:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android SDK and an emulator or physical device
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/SIWAR245/yosser.git
cd yosser
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase (Optional)

Firebase Authentication and Cloud Firestore integration are prepared in the project.

To configure your own Firebase project:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Install FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

3. Configure Firebase:

```bash
flutterfire configure
```

For more information, refer to:

- `docs/ARCHITECTURE.md`
- `docs/BACKEND_FIREBASE.md`

### 4. Run the Application

Check available devices:

```bash
flutter devices
```

Run the application:

```bash
flutter run
```

## Build APK

Generate a release APK:

```bash
flutter build apk --release
```

The APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```
**Siwar Melliti**

[GitHub](https://github.com/SIWAR245) · [LinkedIn](https://www.linkedin.com/in/melliti-siwar/)
