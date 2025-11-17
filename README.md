# Weather App - Flutter Android Application

A Flutter Android application that fetches weather data based on a student index number. The app calculates coordinates from the index, fetches weather information from the Open-Meteo API, and caches the results for offline access.

## 📋 Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Running the App](#running-the-app)
- [Project Structure](#project-structure)
- [How It Works](#how-it-works)
- [Dependencies](#dependencies)
- [Troubleshooting](#troubleshooting)

## ✨ Features

1. **Student Index Input**
   - Pre-filled with `224164H`
   - Automatically calculates coordinates when index changes

2. **Coordinate Calculation**
   - Derives latitude and longitude from student index
   - Formula: `lat = 5 + (firstTwo / 10)`, `lon = 79 + (nextTwo / 10)`
   - Rounded to 2 decimal places

3. **API Integration**
   - Fetches weather data from Open-Meteo API
   - Displays the constructed API URL
   - Shows loading indicator during fetch

4. **Weather Display**
   - Temperature (°C)
   - Windspeed (km/h)
   - Weathercode
   - Last updated timestamp (device clock)

5. **Caching System**
   - Uses SharedPreferences to cache last successful result
   - Automatically shows cached data when offline
   - Displays "(cached)" tag for cached data

6. **Error Handling**
   - Friendly error messages
   - Automatic fallback to cached data on network errors
   - Timeout handling (10 seconds)

7. **Clean UI**
   - Material Design 3
   - Card-based layout
   - Responsive and readable

## 🔧 Prerequisites

Before running this app, ensure you have the following installed:

1. **Flutter SDK** (version 2.17.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Android Studio** or **VS Code**
   - Android Studio: https://developer.android.com/studio
   - VS Code with Flutter extension (optional)

3. **Android SDK**
   - Minimum SDK version: 21 (Android 5.0)
   - Target SDK version: Latest stable

4. **Java Development Kit (JDK)**
   - JDK 8 or higher

5. **Android Device or Emulator**
   - Physical Android device with USB debugging enabled, OR
   - Android emulator configured in Android Studio

## 📦 Installation

### Step 1: Clone or Navigate to Project Directory

```bash
cd "/Users/athmisaynee/Desktop/flutter wireless"
```

### Step 2: Install Flutter Dependencies

Run the following command to install all required packages:

```bash
flutter pub get
```

This will install:
- `http: ^0.13.6` - For making API requests
- `shared_preferences: ^2.1.1` - For local data caching
- `cupertino_icons: ^1.0.2` - For iOS-style icons

### Step 3: Verify Flutter Setup

Check that everything is configured correctly:

```bash
flutter doctor
```

Ensure all required components show a checkmark (✓).

### Step 4: Connect Android Device or Start Emulator

**Option A: Physical Device**
1. Enable Developer Options on your Android device
2. Enable USB Debugging
3. Connect device via USB
4. Verify connection: `flutter devices`

**Option B: Emulator**
1. Open Android Studio
2. Go to Tools > Device Manager
3. Create/Start an Android Virtual Device (AVD)
4. Verify emulator is running: `flutter devices`

## 🚀 Running the App

### Method 1: Using Flutter Command Line

```bash
flutter run
```

This will:
- Build the app
- Install it on your connected device/emulator
- Launch the app
- Enable hot reload for development

### Method 2: Using Android Studio

1. Open Android Studio
2. File > Open > Select the project directory
3. Wait for indexing to complete
4. Click the green "Run" button or press `Shift + F10`

### Method 3: Using VS Code

1. Open VS Code
2. File > Open Folder > Select the project directory
3. Press `F5` or click "Run and Debug"
4. Select "Flutter" from the debug options

## 📁 Project Structure

```
flutter wireless/
├── android/                          # Android platform-specific files
│   ├── app/
│   │   ├── build.gradle              # App-level build configuration
│   │   └── src/main/
│   │       ├── AndroidManifest.xml   # Android app manifest
│   │       └── kotlin/
│   │           └── com/example/weather_app/
│   │               └── MainActivity.kt  # Main Android activity
│   ├── build.gradle                  # Project-level build configuration
│   └── settings.gradle               # Gradle settings
├── lib/
│   └── main.dart                     # Main application code
├── pubspec.yaml                      # Flutter dependencies and metadata
├── analysis_options.yaml             # Linter configuration
├── .gitignore                        # Git ignore rules
└── README.md                         # This file
```

## 🔍 How It Works

### 1. Coordinate Calculation

When a student index is entered (e.g., `224164H`):
- Non-digit characters are stripped: `224164`
- First two digits: `22` → `firstTwo = 22`
- Next two digits: `41` → `nextTwo = 41`
- Latitude: `5 + (22 / 10) = 7.20`
- Longitude: `79 + (41 / 10) = 83.10`

### 2. API Request

The app constructs the API URL:
```
https://api.open-meteo.com/v1/forecast?latitude=7.20&longitude=83.10&current_weather=true
```

### 3. Data Fetching

- Shows loading indicator
- Makes HTTP GET request with 10-second timeout
- Parses JSON response
- Extracts: temperature, windspeed, weathercode

### 4. Caching

- Successful responses are saved to SharedPreferences
- Cache includes: temperature, windspeed, weathercode, timestamp
- On network errors, cached data is automatically loaded
- Cached data is marked with "(cached)" badge

### 5. Error Handling

- Network errors → Shows error message + loads cache if available
- Timeout errors → Shows timeout message + loads cache if available
- Invalid responses → Shows error message
- No cache available → Shows error only

## 📚 Dependencies

### Production Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `http` | ^0.13.6 | HTTP client for API requests |
| `shared_preferences` | ^2.1.1 | Local storage for caching |
| `cupertino_icons` | ^1.0.2 | iOS-style icons |

### Dev Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_test` | Testing framework |
| `flutter_lints` | Linting rules |

## 🐛 Troubleshooting

### Issue: `flutter pub get` fails

**Solution:**
- Check internet connection
- Run `flutter clean` then `flutter pub get`
- Verify `pubspec.yaml` syntax is correct

### Issue: App won't build

**Solution:**
- Run `flutter clean`
- Delete `build/` folder
- Run `flutter pub get`
- Try `flutter run` again

### Issue: No devices found

**Solution:**
- For physical device: Enable USB debugging, check USB connection
- For emulator: Start emulator from Android Studio first
- Run `flutter devices` to verify

### Issue: API request fails

**Solution:**
- Check internet connection
- Verify device/emulator has internet access
- Check if Open-Meteo API is accessible
- App will automatically use cached data if available

### Issue: Cached data not showing

**Solution:**
- Ensure at least one successful API call was made
- Check app permissions (should have internet permission)
- Clear app data and try again

### Issue: Gradle build errors

**Solution:**
- Update Android Studio to latest version
- Update Gradle: `cd android && ./gradlew wrapper --gradle-version=7.5`
- Invalidate caches: File > Invalidate Caches / Restart

### Issue: Kotlin version errors

**Solution:**
- Ensure Kotlin version in `android/build.gradle` matches requirements
- Current version: `1.7.10`

## 📱 Testing the App

1. **Launch the app** - Should show pre-filled index `224164H`
2. **Verify coordinates** - Should show Latitude: 7.20°, Longitude: 83.10°
3. **Check API URL** - Should display the constructed URL
4. **Fetch weather** - Click "Fetch Weather" button
5. **Verify data** - Should display temperature, windspeed, weathercode, and timestamp
6. **Test offline** - Turn off internet, click "Fetch Weather" - should show cached data with "(cached)" tag

## 🔐 Permissions

The app requires the following Android permission:
- `INTERNET` - For making API requests

This is already configured in `AndroidManifest.xml`.

## 📝 Notes

- The app uses device clock time for "Last Updated" timestamp
- Coordinates are calculated automatically when index changes
- Cache persists across app restarts
- API timeout is set to 10 seconds
- All weather values are displayed with appropriate units

## 🎯 Future Enhancements (Optional)

- Add weather code descriptions
- Add weather icons based on weathercode
- Add pull-to-refresh functionality
- Add multiple location support
- Add weather history/charts
- Add dark mode support

## 📄 License

This project is created for educational purposes.

## 👨‍💻 Support

For issues or questions:
1. Check the Troubleshooting section above
2. Verify all prerequisites are installed
3. Check Flutter documentation: https://flutter.dev/docs

---

**Happy Coding! 🚀**

