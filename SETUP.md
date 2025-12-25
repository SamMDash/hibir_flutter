# Hibir Flutter - Setup Guide

## Quick Start (After Codespace Opens)

Run this **single command** in the terminal to install everything:

```bash
bash .devcontainer/setup.sh
```

This will automatically install:
- ✓ Flutter SDK (stable)
- ✓ Android SDK for Android 13 (API 33)
- ✓ Build-tools 33.0.2 + platform-tools
 - ✓ Also installs SDK 36 and BuildTools 28.0.3 (to satisfy Flutter doctor)
- ✓ Google/Android Maven repos (extras)
- ✓ Java 21 (OpenJDK)
- ✓ Git, curl, unzip
- ✓ Configure environment variables (ANDROID_HOME, ANDROID_SDK_ROOT, JAVA_HOME, PATH)

The script takes about 5-10 minutes to complete.

## After Setup

Once setup is complete, you can:

1. **Run Flutter commands:**
   ```bash
   flutter doctor     # Check setup status
   flutter pub get    # Get dependencies
   flutter run        # Run the app
   ```

2. **Start developing:**
   - Open any Dart file and VS Code will highlight Flutter syntax
   - Use the Flutter extension for debugging

## What Gets Installed

- **Flutter**: Latest stable version from GitHub
- **Android SDK**: Platform-tools, build-tools 33.0.2, Android 13 (API 33) platform, sources, Google/Android Maven repos. Also installs `platforms;android-36` and `build-tools;28.0.3` for Flutter doctor compatibility.
- **Java**: OpenJDK 21 with `JAVA_HOME` set
- **Java**: OpenJDK 11 (required for Android build)
- **Environment Variables**: Automatically configured in ~/.bashrc

## Troubleshooting

If you need to re-run setup:
```bash
bash .devcontainer/setup.sh
```

To reload environment variables:
```bash
source ~/.bashrc
```

For Flutter issues:
```bash
flutter doctor -v    # Detailed diagnostics
flutter clean        # Clean build artifacts
```
