# TODO Flutter App

A collaborative TODO application built with Flutter, featuring task sharing and local storage with real-time updates.

## Features

- ✅ Create, update, and delete tasks
- 🔄 Real-time updates using local storage with StreamControllers
- 👥 Share tasks with other users via email
- 📱 Responsive design (works on mobile, tablet, and desktop)
- 🎨 Modern UI with Material Design 3
- ♾️ Infinite list support
- 🏗️ MVVM architecture with Riverpod state management
- 💾 Local persistence using SharedPreferences

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── task_model.dart
│   └── user_model.dart
├── services/                 # Business logic services
│   ├── auth_service.dart
│   ├── task_service.dart
│   ├── share_service.dart
│   └── local_storage_service.dart
├── viewmodels/              # ViewModels with Riverpod
│   ├── auth_viewmodel.dart
│   └── task_viewmodel.dart
├── views/                   # UI screens
│   ├── auth_view.dart
│   ├── home_view.dart
│   ├── task_detail_view.dart
│   └── share_task_view.dart
├── widgets/                 # Reusable UI components
│   ├── custom_input_field.dart
│   ├── custom_list_view.dart
│   ├── task_item_widget.dart
│   ├── loading_widget.dart
│   └── error_widget.dart
└── utils/                   # Utility classes
    └── responsive.dart
```

## Architecture

The app follows **MVVM (Model-View-ViewModel)** architecture:

- **Models**: Data structures representing entities (Task, User)
- **Views**: UI screens that display data and handle user interactions
- **ViewModels**: Business logic and state management using Riverpod
- **Services**: Data access layer (Local Storage, sharing)

## State Management

The app uses **Riverpod** for state management:
- Providers for dependency injection
- StreamProviders for real-time data
- StateNotifierProviders for ViewModels

## Storage

The app uses **SharedPreferences** for local persistence:
- Tasks are stored locally on the device
- User data is stored locally
- Real-time updates are handled via StreamControllers
- Data persists across app restarts

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Run the App

```bash
flutter run
```

That's it! No additional configuration needed. The app works completely offline with local storage.

## Usage

### Authentication

- **Sign Up**: Create a new account with email and password
- **Sign In**: Login with existing credentials
- **Guest Mode**: Continue as anonymous user (for testing)

**Note**: For sharing tasks with other users, both users must be registered in the app. The app will look up users by email address.

### Creating Tasks

1. Tap the "+" button (FAB) on the home screen
2. Enter task title and description
3. Tap "Create"

### Sharing Tasks

1. Open a task you own
2. Tap the share icon
3. Enter the email of the user you want to share with
4. Tap "Share"

**Important**: The user you're sharing with must have already signed up in the app with that email address.

Alternatively, use "Share via Other Media" to share task details via email, SMS, or other apps.

### Real-time Updates

When a task is shared and another user makes changes, those changes will automatically appear in real-time for the task owner and all shared users (within the same app session).

**Note**: Since this app uses local storage, real-time updates only work within the same device. For cross-device synchronization, you would need a backend service like Firebase.

## Responsive Design

The app adapts to different screen sizes:
- **Mobile** (< 600px): Single column layout
- **Tablet** (600px - 1200px): Optimized spacing and sizing
- **Desktop** (> 1200px): Multi-column layout support

## Dependencies

- `flutter_riverpod`: State management
- `shared_preferences`: Local storage
- `share_plus`: Sharing functionality
- `intl`: Date formatting
- `uuid`: Unique ID generation

## Development

### Code Generation (if using Riverpod code generation)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Notes

- All data is stored locally on the device
- Tasks persist across app restarts
- User authentication is handled locally (no password verification in this version)
- For sharing to work, both users must be registered in the app
- Real-time updates work within the same app session
- For production use with cross-device sync, consider integrating a backend service

## Limitations

- **Local Storage Only**: Data is stored only on the device. If you uninstall the app, data will be lost.
- **No Cross-Device Sync**: Tasks created on one device won't appear on another device.
- **Sharing Requirement**: Users must be registered in the app before they can receive shared tasks.
- **No Password Verification**: In this local version, password verification is not implemented for security.

## License

This project is created for educational purposes.
