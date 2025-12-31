# Task Management App

A robust, offline-first task management application built with Flutter, demonstrating Clean Architecture, BLoC state management, and modern UI practices.

## Features

- **Task Management**: Create, Read, Update, and Delete (CRUD) tasks.
- **Offline-First**: Changes are saved locally (`Hive`) immediately and synced with the remote API (`JSONPlaceholder`) in the background.
- **Optimistic UI**: Instant feedback on user actions (e.g., checking a task) while network requests happen asynchronously.
- **Sync Status**: Visual indicators for syncing, online/offline status.
- **Search**: Filter tasks by title.
- **Authentication**: Pseudo-authentication flow with Login/Logout capabilities.
    - use any mock email and non-empty password to login
- **Modern UI**: Google Keep-inspired aesthetics with Material 3 design, dark/light mode support, and smooth animations.

## Architecture & Tech Stack

- **Architecture**: Clean Architecture (Presentation, Domain, Data layers).
- **State Management**: `flutter_bloc`.
- **Networking**: `dio`.
- **Local Storage**: `hive` (NoSQL).
- **Dependency Injection**: `get_it` + `injectable`.
- **Validation**: `dartz` (Either type) and form validation.

## Project Structure

```
lib/
├── core/           # Core utilities (Failure, UseCase, Theme, etc.)
├── data/           # Data layer (Repositories, Data Sources, Models)
├── domain/         # Domain layer (Entities, Repository Interfaces)
├── presentation/   # Presentation layer (BLoCs, Screens, Widgets)
└── injection_container.dart # DI Setup
```

## Getting Started

1. **Clone the repository**:
   ```bash
   git clone https://github.com/GAM3RG33K/tasklist_demo_harshvardhan.git
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run Code Generation** (if you modify injectable/hive classes):
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

## Developer

**Harshvardhan Joshi**
- Email: contact@harshjoshi.dev
- Github: https://github.com/GAM3RG33K
- Website: https://harshjoshi.dev
