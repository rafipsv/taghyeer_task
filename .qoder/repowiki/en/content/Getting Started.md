# Getting Started

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [README.md](file://README.md)
- [instruction.md](file://instruction.md)
- [main.dart](file://lib/main.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [app_routes.dart](file://lib/app/routes/app_routes.dart)
- [app_theme.dart](file://lib/app/theme/app_theme.dart)
- [index.html](file://web/index.html)
- [Podfile](file://ios/Podfile)
- [local.properties](file://android/local.properties)
- [analysis_options.yaml](file://analysis_options.yaml)
- [widget_test.dart](file://test/widget_test.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Prerequisites and Environment Setup](#prerequisites-and-environment-setup)
3. [Installation and Setup](#installation-and-setup)
4. [Development Environment and IDE Recommendations](#development-environment-and-ide-recommendations)
5. [Project Structure Overview](#project-structure-overview)
6. [Running the Application](#running-the-application)
7. [Platform-Specific Instructions](#platform-specific-instructions)
8. [Verification and Testing](#verification-and-testing)
9. [Troubleshooting Common Issues](#troubleshooting-common-issues)
10. [Architecture Overview](#architecture-overview)
11. [Conclusion](#conclusion)

## Introduction
This guide helps you set up and run the Taghyeer Task Flutter application locally. It covers Flutter SDK requirements, project cloning, dependency installation, initial configuration, and running the app across Android, iOS, and Web platforms. The project follows a clean architecture with GetX for state management, routing, and dependency injection, and includes features like authentication, products, posts, and settings tabs.

## Prerequisites and Environment Setup
Before installing the project, ensure your development environment meets the following requirements:

- Flutter SDK: Version constraints are defined in the project configuration.
- Dart SDK: Compatible with the Flutter SDK version specified.
- Android Studio or VS Code with Flutter and Dart extensions installed.
- Android emulator or physical device for Android testing.
- Xcode and iOS simulator or physical device for iOS testing.
- Web browser for Web testing.

Key environment constraints:
- Flutter SDK version requirement is defined in the project configuration.
- The project uses Material Design 3 and modern Flutter APIs.

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L21-L23)

## Installation and Setup
Follow these steps to clone and prepare the project:

1. Clone the repository to your local machine.
2. Open a terminal in the project root directory.
3. Install dependencies using the Flutter package manager:
   - Command: flutter pub get
4. Verify that the project builds successfully:
   - Command: flutter pub get (ensure no errors)
5. Run the application:
   - Command: flutter run

Initial configuration highlights:
- The main entry point initializes GetStorage and sets up theme controller.
- The app checks for existing user data to decide the initial route (login vs main).
- Theme configuration is centralized in the theme controller and theme definitions.

**Section sources**
- [instruction.md](file://instruction.md#L219-L229)
- [main.dart](file://lib/main.dart#L10-L28)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

## Development Environment and IDE Recommendations
Recommended IDEs:
- Android Studio with Flutter and Dart plugins.
- VS Code with Flutter and Dart extensions.

IDE setup tips:
- Enable Flutter and Dart analysis options for better code quality.
- Configure your IDE to use the project's analysis options for linting and formatting.

Quality assurance:
- The project includes analysis options that activate Flutter lints.
- Tests are included to verify basic app behavior.

**Section sources**
- [analysis_options.yaml](file://analysis_options.yaml#L1-L29)
- [widget_test.dart](file://test/widget_test.dart#L1-L10)

## Project Structure Overview
The project follows a layered clean architecture with separate folders for app, core, data, domain, and presentation layers. Key directories and files include:

- lib/main.dart: Application entry point and initial route configuration.
- lib/core/: Shared infrastructure (constants, errors, network, utilities).
- lib/app/: App-level concerns (bindings, controllers, routes, theme).
- lib/data/: Data layer implementations (models, repositories, datasources).
- lib/domain/: Domain entities, use cases, and repository interfaces.
- lib/presentation/: UI screens organized by feature.
- web/: Web-specific assets and configuration.
- android/: Android platform configuration.
- ios/: iOS platform configuration.
- linux/, macos/, windows/: Desktop platform configurations.

Feature coverage:
- Authentication with dummy credentials.
- Products tab with pagination and loading states.
- Posts tab with pagination and loading states.
- Settings tab with theme switching and logout.

**Section sources**
- [instruction.md](file://instruction.md#L140-L216)
- [main.dart](file://lib/main.dart#L1-L54)

## Running the Application
To run the application on supported platforms:

- Android:
  - Connect an Android device or start an emulator.
  - Run: flutter run
- iOS:
  - Ensure Xcode is configured and open the iOS workspace.
  - Run: flutter run
- Web:
  - Start the web server: flutter run -d chrome
  - Or build for production: flutter build web

Initial route logic:
- If user data exists, the app navigates to the main screen.
- Otherwise, it opens the login screen.

**Section sources**
- [instruction.md](file://instruction.md#L219-L229)
- [main.dart](file://lib/main.dart#L19-L27)

## Platform-Specific Instructions
Android:
- Android SDK path and Flutter SDK path are configured in local.properties.
- Ensure Android SDK and platform tools are installed.

iOS:
- CocoaPods integration is handled via the Podfile.
- The Podfile enforces Flutter root detection and installs iOS pods during setup.

Web:
- Web assets and manifest are configured in the web directory.
- The web index.html includes Flutter initialization scripts and manifest references.

Desktop (Linux/macOS/Windows):
- Desktop platforms are included in the project structure and can be run similarly to other platforms.

**Section sources**
- [local.properties](file://android/local.properties#L1-L2)
- [Podfile](file://ios/Podfile#L1-L45)
- [index.html](file://web/index.html#L1-L60)

## Verification and Testing
Verification steps:
- Build and run the app on each target platform.
- Confirm that the initial route is correct based on user data presence.
- Test theme switching functionality.
- Verify that the demo credentials work for authentication.

Testing:
- Basic widget test exists to confirm app loads correctly.
- The test references GetStorage initialization performed in main.dart.

**Section sources**
- [widget_test.dart](file://test/widget_test.dart#L1-L10)
- [main.dart](file://lib/main.dart#L10-L28)

## Troubleshooting Common Issues
Common setup problems and solutions:

- Flutter SDK version mismatch:
  - Ensure your Flutter SDK version satisfies the constraint defined in pubspec.yaml.
- Android SDK path issues:
  - Verify the Android SDK path in local.properties matches your system.
- iOS CocoaPods errors:
  - Run flutter pub get before pod install.
  - Ensure FLUTTER_ROOT is present in generated Xcode build settings.
- Web build issues:
  - Confirm web/index.html includes the Flutter initialization script.
  - Check that the manifest.json file is present in the web directory.
- GetStorage initialization errors:
  - Ensure GetStorage is initialized before accessing stored data in main.dart.

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L21-L23)
- [local.properties](file://android/local.properties#L1-L2)
- [Podfile](file://ios/Podfile#L13-L26)
- [index.html](file://web/index.html#L35-L57)
- [main.dart](file://lib/main.dart#L10-L14)

## Architecture Overview
The application follows a clean architecture pattern with clear separation of concerns:

- Core layer: Contains shared infrastructure like constants, errors, network utilities, and app utilities.
- Domain layer: Defines entities, use cases, and repository interfaces.
- Data layer: Implements repositories and data sources for remote and local data.
- Presentation layer: Manages UI screens, controllers, and routing.
- App layer: Handles app-level concerns like dependency injection bindings, theme management, and routing configuration.

Key architectural components:
- State management and DI: GetX for controllers, routing, and dependency injection.
- Theme management: Centralized theme definitions and theme controller.
- Routing: Named routes defined in app_routes.dart.
- Storage: GetStorage for user data and theme preferences.

```mermaid
graph TB
subgraph "Presentation Layer"
PS["Screens<br/>lib/presentation/screens/*"]
PC["Controllers<br/>lib/app/controllers/*"]
end
subgraph "App Layer"
AR["Routes<br/>lib/app/routes/*"]
AB["Bindings<br/>lib/app/bindings/*"]
AT["Theme<br/>lib/app/theme/*"]
end
subgraph "Domain Layer"
DE["Entities<br/>lib/domain/entities/*"]
DU["Use Cases<br/>lib/domain/usecases/*"]
DR["Repositories Interfaces<br/>lib/domain/repositories/*"]
end
subgraph "Data Layer"
DM["Models<br/>lib/data/models/*"]
DS["Data Sources<br/>lib/data/datasources/*"]
DI["Repositories Implementations<br/>lib/data/repositories/*"]
end
subgraph "Core Layer"
CC["Constants<br/>lib/core/constants/*"]
CE["Errors<br/>lib/core/errors/*"]
CN["Network<br/>lib/core/network/*"]
CU["Utils<br/>lib/core/utils/*"]
end
PS --> PC
PC --> AR
PC --> AT
PC --> DR
DR --> DI
DI --> DS
DS --> DM
DE --> DU
DU --> DR
AT --> AR
AR --> CC
CN --> CC
```

**Diagram sources**
- [instruction.md](file://instruction.md#L140-L216)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_theme.dart](file://lib/app/theme/app_theme.dart#L1-L304)

## Conclusion
You now have the essential steps to install, configure, and run the Taghyeer Task Flutter application across Android, iOS, and Web platforms. The project is structured using clean architecture principles with GetX for state management and routing. Use the troubleshooting section to resolve common setup issues, and leverage the verification steps to ensure everything is working correctly. For deeper exploration, review the project structure and implementation details outlined in the instruction document.