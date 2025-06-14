# AuraVision Dashboard

A web-based dashboard for university campus surveillance, built with Flutter. This app enables admins to monitor security violations, manage cameras, users, and campus areas, and view detailed statistics.

## Prerequisites

- **Flutter**: Version 3.29.3 (stable channel)
- **Dart**: Included with Flutter
- A modern web browser (e.g., Chrome, Firefox)

## Setup Instructions

1. **Install Dependencies**

   Ensure Flutter is installed and set up correctly. Then, fetch the project dependencies:

   ```bash
   flutter pub get
   ```

2. **Enable Web Support**

   If not already enabled, activate Flutter's web support:

   ```bash
   flutter config --enable-web
   ```

## Building the App

To build the app for web:

```bash
flutter build web --release
```

The built files will be located in the `build/web` directory.

## Running Locally

To run the app locally in debug mode on a web browser:

```bash
flutter run -d chrome
```

This will start a local web server and open the app in Chrome. Replace `chrome` with `firefox` or another supported browser if preferred.

## Flutter Version

This project was developed and tested with:

```
Flutter 3.29.3 • channel stable
```

To verify your Flutter version:

```bash
flutter --version
```

If you need to switch to the exact version:

```bash
flutter version 3.29.3
```

## Notes

- Ensure your system has a stable internet connection for fetching dependencies.
- The app is optimized for desktop browsers with a 16:9 aspect ratio (e.g., 1280x720).
- For production deployment, serve the contents of `build/web` using a web server (e.g., Firebase Hosting, Netlify).