# Project Overview

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [README.md](file://README.md)
- [instruction.md](file://instruction.md)
- [main.dart](file://lib/main.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [app_routes.dart](file://lib/app/routes/app_routes.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Troubleshooting Guide](#troubleshooting-guide)
9. [Conclusion](#conclusion)

## Introduction
Taghyeer Task is a Flutter application designed as a practical demonstration of Clean Architecture principles. It showcases a layered structure separating concerns into Core, Domain, Data, and Presentation layers, enabling maintainable, testable, and scalable code. The app integrates modern Flutter tooling and libraries to deliver robust functionality, including user authentication, theme management, and data fetching from remote APIs.

Key goals of the project:
- Demonstrate Clean Architecture in Flutter with clear separation of concerns.
- Implement state management and dependency injection using GetX.
- Manage HTTP client operations via Dio and handle network-related concerns in the Core layer.
- Apply functional programming concepts with Dartz for predictable error handling.
- Provide a responsive UI with light/dark theme support and persistent preferences.

This overview is tailored for developers learning Clean Architecture patterns in Flutter, offering practical insights into how each layer interacts and how technologies are integrated.

## Project Structure
The project follows a feature-based, layer-based organization with dedicated folders for each architectural layer and feature. The structure supports scalability and modularity, aligning with Clean Architecture tenets.

High-level structure overview:
- Core: Shared infrastructure, constants, network utilities, and error handling.
- Domain: Business entities, use cases, and repository interfaces.
- Data: Data sources, models, and repository implementations.
- Presentation: Screens, controllers (GetX), and routing configuration.
- App: Bindings for dependency injection, theme management, and routing pages.

```mermaid
graph TB
subgraph "Presentation"
PS["presentation/screens/*"]
PC["app/controllers/*"]
PR["app/routes/*"]
PT["app/theme/*"]
end
subgraph "Domain"
DE["domain/entities/*"]
DU["domain/usecases/*"]
DR["domain/repositories/*"]
end
subgraph "Data"
DM["data/models/*"]
DS["data/datasources/*"]
DI["data/repositories/*"]
end
subgraph "Core"
CC["core/constants/*"]
CN["core/network/*"]
CE["core/errors/*"]
CU["core/utils/*"]
end
PS --> PC
PC --> DU
DU --> DR
DR --> DI
DI --> DS
DS --> CN
PC --> PR
PC --> PT
CC --> CN
CE --> CU
```

**Diagram sources**
- [instruction.md](file://instruction.md#L140-L216)

**Section sources**
- [instruction.md](file://instruction.md#L140-L216)

## Core Components
This section highlights the primary building blocks that enable the app’s functionality and architecture.

- Application entry point and initialization
  - Initializes GetStorage, sets up ThemeController, checks user session, and launches the app with configured routes and themes.
  - Uses GetMaterialApp for navigation and transitions.

- Dependency Injection and Bindings
  - Centralized DI via GetX Bindings registers clients, repositories, use cases, controllers, and theme management.
  - Ensures loose coupling and easy testing by injecting dependencies lazily.

- Theme Management
  - ThemeController persists theme preference and toggles between light and dark modes.
  - Integrates with GetMaterialApp to apply theme changes globally.

- Networking and HTTP Client
  - DioClient encapsulates base options, interceptors, timeouts, and CRUD helpers.
  - Provides logging in debug mode and centralized request handling.

- Authentication Flow
  - LoginUseCase orchestrates login requests via AuthRepository.
  - AuthRepositoryImpl coordinates remote and local data sources, caches user data, and handles failures.
  - AuthController manages form state, loading indicators, and navigation after successful login.

**Section sources**
- [main.dart](file://lib/main.dart#L10-L53)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L49)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L131)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L7-L115)

## Architecture Overview
Clean Architecture organizes the codebase into layers with distinct responsibilities. The inner layers define abstractions and business rules, while outer layers handle frameworks, UI, and external systems. This separation improves testability, maintainability, and independence from external frameworks.

```mermaid
graph TB
subgraph "Presentation"
AC["AuthController"]
PC["ProductController"]
PostC["PostController"]
SC["SettingsController"]
AR["AppRoutes"]
end
subgraph "Domain"
LU["LoginUseCase"]
PU["GetProductsUseCase"]
PoU["GetPostsUsecase"]
AURepo["AuthRepository"]
PRepo["ProductRepository"]
PoRepo["PostRepository"]
UserE["User"]
ProductE["Product"]
PostE["Post"]
end
subgraph "Data"
ALDS["AuthLocalDataSource"]
ARDS["AuthRemoteDataSource"]
PRDS["ProductRemoteDataSource"]
PoRDS["PostRemoteDataSource"]
AREP["AuthRepositoryImpl"]
PREP["ProductRepositoryImpl"]
PoREP["PostRepositoryImpl"]
UserModel["UserModel"]
ProductModel["ProductModel"]
PostModel["PostModel"]
end
subgraph "Core"
DC["DioClient"]
NI["NetworkInfo"]
AE["ApiEndpoints"]
ACN["AppConstants"]
EX["Exceptions"]
FL["Failures"]
end
AC --> LU
PC --> PU
PostC --> PoU
LU --> AURepo
PU --> PRepo
PoU --> PoRepo
AURepo --> AREP
PRepo --> PREP
PoRepo --> PoREP
AREP --> ALDS
AREP --> ARDS
PREP --> PRDS
PoREP --> PoRDS
ALDS --> UserModel
ARDS --> UserModel
PRDS --> ProductModel
PoRDS --> PostModel
AREP --> DC
PREP --> DC
PoREP --> DC
DC --> AE
DC --> ACN
AREP --> EX
PREP --> EX
PoREP --> EX
AC --> AR
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L7-L115)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L131)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L11)

## Detailed Component Analysis

### Authentication Feature
The authentication feature demonstrates Clean Architecture end-to-end:
- Domain: Defines the LoginUseCase and AuthRepository interface.
- Data: Implements AuthRepository using remote and local data sources, models, and error handling.
- Presentation: Uses AuthController to manage UI state, form validation, and navigation.

```mermaid
sequenceDiagram
participant UI as "Login Screen"
participant AC as "AuthController"
participant LU as "LoginUseCase"
participant AR as "AuthRepositoryImpl"
participant RDS as "AuthRemoteDataSource"
participant LDS as "AuthLocalDataSource"
UI->>AC : "Submit login"
AC->>LU : "Execute login(username, password)"
LU->>AR : "login(username, password)"
AR->>RDS : "login(username, password)"
RDS-->>AR : "UserModel"
AR->>LDS : "cacheUser(userModel)"
AR-->>LU : "Right(User)"
LU-->>AC : "Either<Failure, User>"
AC->>AC : "Set user, update state"
AC-->>UI : "Navigate to Main"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L59-L82)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L18-L34)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L39-L50)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L7-L115)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)

### Theme Management
Theme management is handled by ThemeController, which persists user preference and updates the app theme dynamically.

```mermaid
flowchart TD
Start(["App Launch"]) --> LoadTheme["Load saved theme from storage"]
LoadTheme --> HasPref{"Theme preference exists?"}
HasPref --> |Yes| ApplyPref["Apply stored theme mode"]
HasPref --> |No| DefaultLight["Default to light theme"]
ApplyPref --> Toggle{"User toggles theme?"}
DefaultLight --> Toggle
Toggle --> |Yes| SaveNew["Save new theme mode to storage"]
SaveNew --> ChangeTheme["Change app theme mode"]
ChangeTheme --> UpdateUI["Rebuild UI with new theme"]
Toggle --> |No| End(["Idle"])
UpdateUI --> End
```

**Diagram sources**
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L48)

**Section sources**
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L49)

### Data Fetching and HTTP Client
Networking is centralized in DioClient, which configures timeouts, headers, interceptors, and CRUD helpers. It integrates with Core constants and endpoints to provide a unified HTTP layer.

```mermaid
classDiagram
class DioClient {
+dio Dio
+get(path, queryParameters, options) Response
+post(path, data, queryParameters, options) Response
+put(path, data, queryParameters, options) Response
+delete(path, data, queryParameters, options) Response
}
class ApiEndpoints {
+baseUrl String
}
class AppConstants {
+connectTimeout int
+receiveTimeout int
}
DioClient --> ApiEndpoints : "uses"
DioClient --> AppConstants : "uses"
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L131)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L131)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

### Routing and Navigation
Routing is implemented using GetX with named routes and pages. The initial route is determined by authentication state, and navigation is performed using Get directives.

```mermaid
sequenceDiagram
participant Main as "main.dart"
participant GS as "GetStorage"
participant TC as "ThemeController"
participant App as "MyApp"
Main->>GS : "Initialize storage"
Main->>TC : "Create and initialize ThemeController"
Main->>GS : "Read user data"
GS-->>Main : "User JSON or null"
Main->>App : "Run app with initialRoute"
App->>App : "Configure GetMaterialApp"
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L11)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L53)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L11)

## Dependency Analysis
The project leverages a curated set of dependencies to implement Clean Architecture effectively. The dependency graph illustrates how modules depend on each other and how inversion of control is achieved via GetX Bindings.

```mermaid
graph TB
subgraph "App"
MB["InitialBinding"]
MC["MyApp"]
end
subgraph "GetX"
DI["DioClient"]
GS["GetStorage"]
CT["Connectivity"]
TC["ThemeController"]
end
subgraph "Domain"
LU["LoginUseCase"]
AURepo["AuthRepository"]
end
subgraph "Data"
AREP["AuthRepositoryImpl"]
ARDS["AuthRemoteDataSource"]
ALDS["AuthLocalDataSource"]
end
subgraph "Core"
AE["ApiEndpoints"]
ACN["AppConstants"]
end
MB --> DI
MB --> GS
MB --> CT
MB --> TC
MB --> LU
MB --> AURepo
MB --> AREP
AREP --> ARDS
AREP --> ALDS
LU --> AURepo
DI --> AE
DI --> ACN
MC --> TC
```

**Diagram sources**
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L131)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [main.dart](file://lib/main.dart#L30-L53)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L30-L58)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)

## Performance Considerations
- Use lazy initialization for dependencies to minimize startup overhead.
- Leverage Dio interceptors for request/response logging only in debug builds to avoid production overhead.
- Persist theme and user preferences to reduce repeated computations and improve UX.
- Keep controllers lightweight; delegate heavy operations to repositories and data sources.
- Use pagination and pull-to-refresh thoughtfully to balance responsiveness and network usage.

## Troubleshooting Guide
Common issues and resolutions:
- Authentication failures
  - Verify network connectivity and API endpoint availability.
  - Inspect Dio interceptors for request/response logs in debug mode.
  - Confirm local storage keys and user session caching.

- Theme not persisting
  - Ensure theme preference is written to storage and loaded during initialization.
  - Check ThemeController update triggers and Get.changeThemeMode invocations.

- Build and runtime errors
  - Review dependency versions and compatibility in pubspec.yaml.
  - Confirm GetX Bindings registration order and controller lifecycle.

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L22-L34)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L48)
- [pubspec.yaml](file://pubspec.yaml#L30-L58)

## Conclusion
Taghyeer Task exemplifies Clean Architecture in Flutter by clearly separating concerns across layers, integrating state management and dependency injection with GetX, and applying functional programming principles with Dartz. The app’s modular structure, centralized networking via Dio, and robust theme management provide a solid foundation for scalable development. Developers can use this project as a practical reference for implementing similar architectures in real-world applications.