# Sachet - Government Complaint Portal

A Flutter mobile application that allows citizens to report city issues like garbage collection problems, broken street lights, road damage, and other municipal concerns to the government.

## Features

### 🔐 **Authentication**
- Simple ID and Password based login
- Demo mode for testing (any credentials work)
- Secure session management

### 📱 **Core Functionality**
- **Submit Complaints**: Report city issues with detailed descriptions
- **Photo Evidence**: Capture and attach photos to complaints
- **Location Services**: Automatically capture location coordinates
- **Category Selection**: Choose from predefined issue categories
- **Complaint Tracking**: View and track submitted complaints
- **Status Updates**: Monitor complaint status (Pending, In Progress, Resolved, Rejected)

### 🏛️ **Government-Ready Design**
- Professional, government-standard UI/UX
- Accessibility compliance
- Simple and intuitive interface for all citizens
- Responsive design for various screen sizes

## Issue Categories

- Garbage Collection
- Street Lights
- Road Damage
- Water Supply
- Drainage
- Public Transport
- Noise Pollution
- Other

## Technical Stack

### 🛠️ **Framework & Language**
- **Flutter 3.24+**: Cross-platform mobile development
- **Dart**: Programming language

### 📦 **Key Packages**
- `provider`: State management
- `image_picker`: Camera functionality
- `geolocator`: Location services
- `permission_handler`: App permissions
- `shared_preferences`: Local data storage
- `http`: API communication
- `firebase_messaging`: Push notifications (ready for integration)

## Getting Started

### Prerequisites
- Flutter SDK 3.24 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code

### Installation

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Run the app**
   ```bash
   # For web
   flutter run -d chrome
   
   # For Android (with emulator/device connected)
   flutter run -d android
   
   # For Windows desktop
   flutter run -d windows
   ```

### Demo Usage

1. **Login**: Enter any User ID and Password (demo mode)
2. **Submit Complaint**: 
   - Fill in the complaint form
   - Select appropriate category
   - Optionally add photo and location
   - Submit the complaint
3. **Track Complaints**: View submitted complaints in "My Complaints"

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── complaint.dart
│   └── user.dart
├── services/                 # Business logic
│   ├── auth_service.dart
│   ├── complaint_service.dart
│   └── location_service.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   └── complaint_provider.dart
└── screens/                  # UI screens
    ├── login_screen.dart
    ├── home_screen.dart
    ├── complaint_form_screen.dart
    └── my_complaints_screen.dart
```

**Sachet** - Making citizen-government interaction simple, transparent, and efficient.
