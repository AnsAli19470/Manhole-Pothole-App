# Quick Setup Guide

## Prerequisites
- Flutter SDK installed and configured
- Android Studio / VS Code with Flutter extensions
- An emulator or physical device

## Installation Steps

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Optional: Add Arabic Fonts**
   - Download Cairo font from [Google Fonts](https://fonts.google.com/specimen/Cairo)
   - Extract and place `Cairo-Regular.ttf` and `Cairo-Bold.ttf` in the `fonts/` directory
   - If fonts are not added, the app will use system fonts

3. **Run the App**
   ```bash
   flutter run
   ```

## Testing Credentials

### Citizen Account 1:
- National ID: `1234567890`
- Password: `password123`

### Citizen Account 2:
- National ID: `0987654321`
- Password: `password123`

### Authority Account:
- Username: `admin` or `admin@amaar.sa`
- Password: `admin123`

## Features to Test

1. **Language Toggle**: Click EN/AR buttons on splash screen or app bars
2. **Report Issue**: Use the FAB or "Report Issue" card to submit a report
3. **AI Simulation**: After taking a photo, wait 2 seconds for AI analysis
4. **Track Reports**: View all your submitted reports with status
5. **Rewards**: Check your points and badges
6. **Authority Flow**: Login as authority to review and accept/reject reports

## Troubleshooting

- **Package errors**: Run `flutter clean` then `flutter pub get`
- **Image picker not working**: Ensure camera permissions are granted
- **Font errors**: Comment out the fonts section in `pubspec.yaml` if fonts are missing
