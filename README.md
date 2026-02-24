# Amaar - Smart City Reporting App

A comprehensive Flutter application for citizens to report city issues (like potholes) using AI classification, and for authorities to track and resolve them.

## Features

- 🌍 **Bilingual Support**: Full English/Arabic support with RTL layout
- 🎨 **Material 3 Design**: Modern UI with Saudi Green color scheme
- 📱 **Citizen Flow**: Report issues, track reports, earn rewards
- 🏛️ **Authority Flow**: Review, accept/reject reports, view analytics
- 🤖 **AI Simulation**: Automatic issue classification from photos
- 🎯 **Rewards System**: Points and badges for active citizens

## Tech Stack

- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Navigation**: GoRouter
- **Internationalization**: flutter_localizations & intl
- **Charts**: fl_chart
- **Image Picker**: image_picker

## Setup Instructions

1. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```

2. **Add Arabic fonts** (optional):
   - Download Cairo font from Google Fonts
   - Place font files in `fonts/` directory
   - Update `pubspec.yaml` fonts section if needed

3. **Run the app**:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── data/
│   └── mock_data.dart          # Mock data for users, reports, rewards
├── models/
│   ├── report.dart              # Report model
│   ├── user.dart                # User model
│   └── reward.dart              # Reward model
├── providers/
│   ├── auth_provider.dart       # Authentication state
│   ├── language_provider.dart   # Language/locale state
│   └── report_provider.dart     # Report management state
├── screens/
│   ├── splash_screen.dart       # Splash screen with language toggle
│   ├── role_selection_screen.dart
│   ├── citizen/
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── dashboard_screen.dart
│   │   ├── home_tab.dart
│   │   ├── track_tab.dart
│   │   ├── rewards_tab.dart
│   │   ├── account_tab.dart
│   │   └── report_issue_screen.dart
│   └── authority/
│       ├── login_screen.dart
│       ├── dashboard_screen.dart
│       ├── report_detail_screen.dart
│       └── analytics_screen.dart
├── utils/
│   ├── app_localizations.dart   # Translation system
│   ├── app_theme.dart           # Theme configuration
│   └── app_router.dart          # Navigation routes
├── widgets/
│   └── language_toggle.dart     # Language switcher widget
└── main.dart                    # App entry point
```

## Mock Credentials

### Citizen Login:
- **National ID**: `1234567890` or `0987654321`
- **Password**: `password123`

### Authority Login:
- **Username**: `admin` or `admin@amaar.sa`
- **Password**: `admin123`

## Key Features Implementation

### Language Toggle
- Available on splash screen and all app bars
- Switches between English (LTR) and Arabic (RTL)
- All text dynamically translates

### Citizen Dashboard
- **Home Tab**: Stats, points, quick report button
- **Track Tab**: View all reports with status filters
- **Rewards Tab**: Points, levels, badges
- **Account Tab**: Edit profile, logout
- **FAB**: Quick report issue button

### Issue Reporting
- Take photo with camera
- AI simulation analyzes image (2-second delay)
- Auto-detects issue type with confidence score
- Submit report with description and location

### Authority Dashboard
- **Tabs**: Accepted, Pending (default), Rejected
- **Detail View**: Full report info, accept/reject actions
- **Analytics**: Pie chart of issue types

## Color Scheme

- **Primary Green**: `#006C35` (Saudi Green)
- **Secondary Green**: `#E6F4EA` (Light accent)
- **Light Green**: `#B8E6C1` (Additional accent)

## Notes

- Image picker requires camera permissions (configure in AndroidManifest.xml and Info.plist)
- Mock data is stored in memory (resets on app restart)
- AI classification is simulated with random results
- Location is currently hardcoded (can be integrated with geolocation)

## Future Enhancements

- Real backend API integration
- Actual AI/ML model for image classification
- Real-time location detection
- Push notifications
- Chat functionality between citizens and authorities
- Advanced analytics and reporting
