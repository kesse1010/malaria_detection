# Malaria Detection (MalariaScan)

A Flutter app for on-device screening of blood smear images for malaria parasites, using TensorFlow Lite.

> **Disclaimer:** This app is a screening aid only. It is not a validated diagnostic tool, and results must be confirmed by a qualified health professional.

## Features
- Capture an image with the camera or choose one from the gallery
- On-device classification with a confidence score
- Scan history saved locally, with an option to clear it
- Performance screen showing device details and average inference and preprocessing times
- Selectable accent colors

## How it works
1. The image is rotated to its correct orientation and resized to 224 × 224.
2. Pixel values are scaled to the range 0–1.
3. The model (`assets/Model/malaria.tflite`) runs on the CPU.
4. The app reports the most likely class: **Parasite**, **Uninfected** or **Other**.

## Tech stack
Flutter, Dart, `tflite_flutter`, `image`, `image_picker`, `provider`, `shared_preferences`

## Getting started
You need a Flutter SDK that includes Dart 3.10.8 or newer.

```bash
flutter pub get
flutter run
```

## Project structure
```
lib/
  main.dart     App entry point, theme and routes
  screens/      User interface
  services/     Model inference, scan history and theme
assets/Model/   TensorFlow Lite model and labels
```