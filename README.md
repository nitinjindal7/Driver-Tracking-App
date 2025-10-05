Driver Saarthi - Full Flutter Android-ready scaffold
==================================================

What's included:
 - Full Flutter project structure with android/ files (basic Gradle and AndroidManifest).
 - lib/ with main.dart, screens (login, dashboard), services (db caching), models (location point).
 - Google Maps integration (google_maps_flutter). You must add your Google Maps API key in AndroidManifest as meta-data.
 - Offline caching using sqflite: recorded location points are stored locally and shown in the dashboard.
 - Map view to visualize recorded markers.
 - Route editor screen (placeholder for map-based route editing).
 - Scheduled shifts screen (placeholder).
 - Simple analytics screen showing total cached points.
 - Unit test (test/widget_test.dart).

How to run on Android device:
1. Install Flutter and Android SDK.
2. Unzip project and open in VS Code/Android Studio or terminal.
3. Run: flutter pub get
4. Add Google Maps API key to android/app/src/main/AndroidManifest.xml (uncomment and replace YOUR_API_KEY).
5. Ensure local.properties points to your Android SDK, or open project in Android Studio to generate local properties.
6. Run: flutter run

Notes / Next steps:
 - This is a scaffold. Backend APIs for driver assignment, scheduled shifts sync, route persistence, and analytics upload are not implemented. Hooks are present in the UI where you can call your APIs.
 - Permission prompts and location polling are implemented using geolocator; on Android make sure to handle background location policy if you want tracking while app is backgrounded.
 - For production, add app icons, signing configs, proguard rules, and integrate a backend (Firebase or custom REST).
