# Launch Error Troubleshooting

## Common Launch Errors & Solutions

### 1. "No devices found"
**Solution:**
- Start an Android emulator: Android Studio → AVD Manager → Start emulator
- Or connect a physical device with USB debugging enabled
- Check: `flutter devices`

### 2. "Gradle build failed"
**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### 3. "Packages not installed"
**Solution:**
```bash
flutter pub get
```

### 4. "SDK not found" or "Android SDK issue"
**Solution:**
- Open Android Studio
- Go to: File → Settings → Appearance & Behavior → System Settings → Android SDK
- Install required SDK components
- Set ANDROID_HOME environment variable

### 5. "Build failed" or "Compilation error"
**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

### 6. App crashes on launch
**Check:**
- Look at console/terminal for error message
- Check if all dependencies are installed
- Verify Flutter setup: `flutter doctor`

### 7. "Unable to locate Android SDK"
**Solution:**
- Install Android Studio
- Set ANDROID_HOME in environment variables
- Or specify SDK path: `flutter config --android-sdk <path>`

## Quick Fix Steps

1. **Clean and rebuild:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Check Flutter setup:**
   ```bash
   flutter doctor
   ```
   Fix any issues shown

3. **Verify device:**
   ```bash
   flutter devices
   ```
   Make sure at least one device is listed

4. **Check for errors:**
   - Look at the terminal/console output
   - Check for red error messages
   - Share the exact error message for help

## Still Not Working?

Share the **exact error message** you see when trying to launch, and I can help fix it!
