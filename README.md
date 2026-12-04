# TP2

Flutter application developed for TP2 - Ecom. It provides email/password
authentication, a clothing catalogue, a shopping cart, user profiles, and
local automatic clothing recognition.

## Pour le professeur

### Les images utilisées

![Image test 1](image_test/images.jpeg)
![Image test 2](image_test/jean.jpg)
![Image test 3](image_test/sweatshirt.jpeg)
![Image test 4](image_test/test1.jpg)
![Image test 5](image_test/test2.jpg)

### Login utilisés pour les test

- Login 1 : test1@tp2.com
- Login 2 : test2@tp2.com
- Mot de passe : 12345678


## Features

- Sign in with Firebase Authentication
- Browse clothing from Cloud Firestore
- View clothing details
- Add and remove items from the shopping cart
- Add clothing manually or from a photo
- Suggest a clothing title and category with an on-device LiteRT model
- Edit and save profile information
- Sign out
- Responsive interface for mobile and desktop

## Technology

- Flutter and Dart
- Material 3
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Image Picker
- LiteRT / TensorFlow Lite
- MobileNetV3 Small

## Requirements

Install the following tools before running the project:

1. Flutter SDK 3.38 or later
2. Dart SDK 3.10 or later
3. Google Chrome for Flutter Web
4. Android Studio and an Android emulator, or a physical Android device
5. Firebase CLI and FlutterFire CLI for changing Firebase configuration
6. Git

Verify the installation:

```powershell
flutter --version
dart --version
flutter doctor
```

Resolve every required item reported by `flutter doctor` before starting the
application. The project is currently prepared for Flutter Web and Android.

## Project setup

### 1. Clone the repository

```powershell
git clone https://github.com/Belrayy/TP2-Flutter-Belhafiane-Rayyane.git
cd TP2-Flutter-Belhafiane-Rayyane
```

If the repository has already been downloaded, open a terminal in the project
root. The project root must contain `pubspec.yaml`, `lib/`, and `assets/`.

### 2. Install dependencies

```powershell
flutter pub get
```

### 3. Check the Firebase project

The repository already contains FlutterFire configuration in
`lib/firebase_options.dart` and Android configuration in
`android/app/google-services.json`.

Firebase must provide:

- Email/password authentication enabled in Firebase Authentication
- Cloud Firestore enabled
- Firebase Storage enabled
- Network access to the configured Firebase project
- Firestore rules that allow the application's signed-in users to read,
  create, update, and delete their permitted data
- Storage rules that allow signed-in users to upload clothing images

The app currently initializes Firebase in `main.dart` using the existing
configuration, so no additional Firebase initialization is needed for the
default Web and Android setup.

If you are using another Firebase project, create new configuration instead
of editing `firebase_options.dart` manually:

```powershell
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure
```

Make sure your shell can find globally activated Dart executables. If
`flutterfire` is not found, add the Dart global package directory shown by
`dart pub global activate flutterfire_cli` to the Windows `PATH`.

## Run on Flutter Web

Start the app on Chrome:

```powershell
flutter run -d chrome
```

Or start a fixed local server:

```powershell
flutter run -d chrome --web-hostname localhost --web-port 8080
```

Then open `http://localhost:8080` if the browser does not open automatically.

Important Web notes:

- Chrome should allow network access to Firebase.
- LiteRT loads its Web runtime from a CDN.
- The bundled model and selected image remain local.
- If the CDN is blocked or unavailable, automatic recognition may fail, but
  manual clothing entry should still be available.
- Firebase Authentication and Firestore must allow the Web application's
  current domain.

## Run on Android

Start an emulator or connect a physical device.

List the available devices:

```powershell
flutter devices
```

Start the app:

```powershell
flutter run -d <device-id>
```

For an Android emulator started from Android Studio, it is also possible to
run:

```powershell
flutter emulators
flutter emulators --launch <emulator-id>
flutter run
```

Before connecting a real Android device, enable Developer Options and USB
Debugging, accept the computer authorization prompt, and confirm that
`flutter devices` detects the device.

## Run in Visual Studio Code

1. Open the project folder in VS Code.
2. Install the Flutter and Dart extensions.
3. Open `lib/main.dart`.
4. Select Chrome or an Android device in the status bar.
5. Press `F5` or run **Dart: Start Debugging**.

## Application usage

1. Open the app.
2. Sign in with an existing Firebase Authentication account.
3. Use **Acheter** to browse the clothing collection.
4. Open an item to view its information and add it to the cart.
5. Open **Panier** to review the selected items and remove them.
6. Open **Profil** to edit personal information or add clothing.
7. Use the automatic clothing option to select a photo. Review the suggested
   title and category before saving.

An account must exist in Firebase Authentication before the login screen can
be used. This project does not include a public registration screen.

## Add clothing

The profile screen offers manual and automatic clothing entry.

Manual entry requires:

- An image
- A title
- A category
- A size
- A brand
- A valid integer price in MAD

Automatic entry uses the bundled model to suggest a title and category.
The suggestion is not guaranteed to be accurate and remains editable.

The bundled model files are:

- `assets/models/mobilenet_v3_small_075.tflite`
- `assets/models/imagenet_labels.txt`

They are declared in `pubspec.yaml` and are required at runtime.

## Tests

Run the test suite:

```powershell
flutter test
```

Run static analysis:

```powershell
flutter analyze
```

Format the Dart source:

```powershell
dart format lib test
```

## Production build

Build the Web application:

```powershell
flutter build web
```

The deployable Web output is created in `build/web`.

Build an Android APK:

```powershell
flutter build apk --release
```

The APK is created in `build/app/outputs/flutter-apk/app-release.apk`.

Build an Android App Bundle:

```powershell
flutter build appbundle --release
```

The bundle is created in `build/app/outputs/bundle/release/app-release.aab`.

## Firebase configuration for a new project

Run `flutterfire configure` and select the platforms you need. Then make sure
the following services are enabled in the Firebase console:

1. Authentication
   - Enable **Email/Password** under Sign-in method.
   - Create at least one test user.
2. Cloud Firestore
   - Create a database.
   - Deploy rules that allow each authenticated user to access the required
     `profiles`, `clothing`, and `cart` data.
3. Firebase Storage
   - Create a storage bucket.
   - Configure upload rules for authenticated users.

Firestore collection names and document structure are also used directly by
the services in `lib/services/`. Inspect those files before changing the
database structure.

## Platform support

- Flutter Web: configured
- Android: configured
- iOS: contains Firebase configuration values, but a complete `GoogleService-Info.plist`
  setup and an iOS build may still be required
- Windows, macOS, and Linux: not configured by `lib/firebase_options.dart`

## Troubleshooting

### `flutterfire: command not found`

Activate the CLI and add the Dart global package directory to `PATH`:

```powershell
dart pub global activate flutterfire_cli
```

### Firebase initialization error

Confirm that `lib/firebase_options.dart` belongs to the same Firebase project
as `android/app/google-services.json`. On Web, confirm that the app domain is
authorized in Firebase Authentication.

### Login fails

- Check that Email/Password authentication is enabled.
- Check that the account exists in Firebase Authentication.
- Check that the device or browser has internet access.
- Check Firebase Authentication configuration and rules.

### Clothing or cart data does not load

- Confirm that Cloud Firestore is enabled.
- Confirm that Firestore rules allow the signed-in user to read the required
  collections.
- Check the browser or device console for permission-denied errors.

### Image upload fails

- Confirm that Firebase Storage is enabled.
- Confirm that Storage rules permit the signed-in user to upload.
- Try a smaller image.
- Check that the selected platform has photo-gallery permissions.

### Automatic recognition fails

- Confirm that both model assets exist in `assets/models`.
- Confirm that `pubspec.yaml` declares both assets.
- Run `flutter pub get`.
- Try again with an internet connection on Web so LiteRT's Web runtime can load.
- Select the category manually if recognition cannot produce a suggestion.

### Device or browser not listed

```powershell
flutter doctor -v
flutter devices
```

Also restart the Android emulator, reconnect the USB cable, enable USB
Debugging, or restart Chrome.
