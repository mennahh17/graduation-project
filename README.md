# PlantX

A Flutter app that helps people look after their plants. Take a photo of a leaf and PlantX identifies the disease **on the device** and suggests what to do next.

Computer science graduation project, built by a team of six. I worked on the backend: Firebase authentication, the Firestore data model, Cloudinary image storage and the diagnosis API.

[Figma design](https://www.figma.com/design/NQBnCmrJFoP1NDKxhtEdfq/graduation-project?node-id=0-1)

## Features

- **Leaf diagnosis** for apple, potato and tomato: 17 classes, with a treatment suggestion for each. It warns when the photo doesn't match the chosen plant or the result is uncertain.
- **My plants:** plant profiles, notes, watering and fertilizer reminders, growth tracking and diagnosis history.
- **Community:** posts, comments, followers, real-time chat and plant exchange listings.
- **Weather** and forecast for the user's location.

## Architecture

```mermaid
flowchart LR
  App[Flutter app] --> Model[EfficientNetB0<br/>TFLite, on device]
  App --> Auth[Firebase Auth]
  App --> DB[(Cloud Firestore)]
  App --> Img[Cloudinary images]
  App --> W[OpenWeather API]
  API[Flask API<br/>optional] --> Model2[Same TFLite model]
```

| Layer | Tools |
|---|---|
| Mobile | Flutter, Dart |
| Backend services | Firebase Auth, Cloud Firestore, Cloud Messaging, Cloudinary |
| Machine learning | TensorFlow, EfficientNetB0, TensorFlow Lite, PlantVillage dataset |
| API | Python, Flask |

## Project structure

```
lib/             Flutter app, organised by feature
assets/models/   TFLite model used by the app and the API
backend/         Flask diagnosis API
ml_pipeline/     dataset analysis, training, Grad-CAM, TFLite conversion
plantx_android/  separate Android version in Kotlin
```

## Run the app

You need the Flutter SDK (Dart 3.10 or newer) and a Firebase project with Authentication and Firestore enabled.

```bash
git clone https://github.com/mennahh17/graduation-project.git
cd graduation-project
flutter pub get
flutterfire configure        # creates lib/firebase_options.dart
flutter run --dart-define=OPENWEATHER_API_KEY=your_key
```

## Run the API

```bash
cd backend
pip install -r requirements.txt
python app.py                # http://localhost:5000

curl -F "image=@leaf.jpg" -F "plant_name=tomato" http://localhost:5000/diagnose
```

The response has `disease`, `confidence`, `status` and `recommendation`.

## Limitations

- The model only knows apple, potato and tomato leaves. Other plants can get a wrong answer.
- PlantVillage photos have plain backgrounds, so results on photos taken outdoors may be weaker.
