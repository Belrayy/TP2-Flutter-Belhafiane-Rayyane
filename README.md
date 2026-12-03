# tp2_belhafiane_rayyane

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Local clothing recognition

The automatic clothing-entry option uses a bundled MobileNetV3 Small model.
Image inference runs on the device; the selected photo is not sent to an AI
service. The suggested title and category remain editable. Its ImageNet
benchmark is not a measured accuracy rate for clothing photos, so a 60%
clothing-recognition success rate has not been verified.

This project requires Dart 3.10 or later. After installing a compatible
Flutter SDK, run `flutter pub get`. On Flutter Web, LiteRT loads its Web
runtime from its CDN; the model and image inference remain local.
