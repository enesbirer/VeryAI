# VeryAI — Camera-Assisted Environment Companion

VeryAI is a Flutter mobile prototype exploring camera-based environmental awareness and voice feedback. The project focuses on accessible interaction patterns, including large touch targets, gesture-based actions and text-to-speech announcements.

It is an experimental assistive-technology concept, not a certified safety or navigation device.

## Prototype capabilities

- Camera-based scene capture for environment analysis
- AI-assisted object or obstacle descriptions
- Voice feedback through text-to-speech
- Gesture-oriented interactions, including device movement and touch actions
- Room and item organisation concepts

Actual detection quality and feature availability depend on the device, permissions and configured AI service.

## Technology

- Flutter and Dart
- Google Gemini API (google_generative_ai)
- Camera plugin
- flutter_tts for spoken feedback
- sensors_plus for device sensor input
- shared_preferences for local preferences
- flutter_dotenv for environment configuration

## Requirements and setup

Use a Flutter SDK compatible with the Dart constraint in pubspec.yaml, plus an Android or iOS device/emulator with camera support.

```bash
flutter pub get
flutter run
```

Create a local `.env` file in the project root with `GEMINI_API_KEY=your_api_key_here`. Do not commit real API keys. The repository includes `.env.example` as a reference.

## Accessibility and safety

Camera and AI outputs may miss objects, misidentify scenes or provide delayed information. Do not rely on this prototype for crossing roads, avoiding hazards or other safety-critical decisions. Always use established mobility aids and independent judgement.

## Project status

Prototype / ongoing development. Device testing and model behaviour may vary.
