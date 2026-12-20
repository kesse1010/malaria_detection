# Malaria Detection (MalariaScan)

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![TensorFlow Lite](https://img.shields.io/badge/TensorFlow%20Lite-FF6F00?logo=tensorflow&logoColor=white)

A Flutter app that screens blood smear images for malaria parasites with a TensorFlow Lite model running entirely on the device.

> **Disclaimer:** This is a screening aid, not a validated diagnostic tool. Results must be confirmed by a qualified health professional.

## Contents
[Features](#features) · [Architecture](#architecture) · [Workflow](#analysis-workflow) · [Navigation](#app-navigation) · [Model](#model) · [Getting started](#getting-started) · [Limitations](#limitations)

## Features
- Image capture from the camera or selection from the gallery
- On-device classification with a confidence score
- Local scan history with an option to clear it
- Performance screen with device details and average timings
- Selectable accent colors

## Architecture

```mermaid
flowchart TB
    subgraph UI["Presentation layer (lib/screens)"]
        Scan[Scan]
        History[History]
        Stats[Statistics]
        Home[Home]
    end
    subgraph Services["Service layer (lib/services)"]
        TFL[TFLiteService]
        HS[HistoryService]
        TS[ThemeService]
    end
    subgraph Data["On-device resources"]
        Model[(malaria.tflite)]
        Prefs[(SharedPreferences)]
    end
    Scan --> TFL --> Model
    Scan --> HS
    History --> HS
    Stats --> HS
    HS --> Prefs
    Home --> TS
```

## Analysis workflow

```mermaid
sequenceDiagram
    actor User
    participant Scan as Scan screen
    participant TFL as TFLiteService
    participant HS as HistoryService
    User->>Scan: Capture or choose an image
    User->>Scan: Tap Start Analysis
    Scan->>TFL: runModelOnImage(file)
    TFL->>TFL: Decode, fix orientation, resize, normalize
    TFL->>TFL: Run inference on CPU
    TFL-->>Scan: Label, confidence, timings
    Scan->>HS: saveResult()
    Scan-->>User: Show result
```

### Image processing pipeline

```mermaid
flowchart LR
    A[Input image] --> B[Correct orientation] --> C[Resize to 224 x 224] --> D[Scale RGB to 0-1] --> E[TFLite model] --> F{Highest score}
    F --> G[Parasite]
    F --> H[Uninfected]
    F --> I[Other: shown as invalid image]
```

## App navigation

```mermaid
flowchart LR
    Splash --> Welcome --> Home
    Home --> Scan
    Home --> History
    Home --> Statistics
    Home --> About
    Scan --> History
```

## Model

| Property | Value |
|---|---|
| File | `assets/Model/malaria.tflite` |
| Input | 224 × 224 RGB, float values from 0 to 1 |
| Output | Scores for `Other`, `Parasite`, `Uninfected` |
| Runtime | `tflite_flutter`, CPU |

## Tech stack

| Purpose | Package |
|---|---|
| Inference | `tflite_flutter` |
| Image processing | `image` |
| Camera and gallery | `image_picker` |
| State management | `provider` |
| Storage | `shared_preferences` |
| Device information | `device_info_plus` |

## Project structure
```
lib/
├── main.dart        App entry point, theme and routes
├── screens/         User interface
└── services/        Inference, history and theme
assets/
└── Model/           TensorFlow Lite model and labels
```

## Getting started
Requirements: a Flutter SDK with Dart 3.10.8 or newer, and an Android device or emulator.

```bash
git clone https://github.com/kesse1010/malaria_detection.git
cd malaria_detection
flutter pub get
flutter run
```

## Limitations
- The repository does not document the training data or model accuracy.
- The app is not clinically validated.
- iOS needs camera and photo library usage descriptions in `Info.plist` before image capture will work.
