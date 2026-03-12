# Controllers

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart)
- [user.dart](file://lib/domain/entities/user.dart)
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
This document explains the Controller layer implementation in the application, focusing on the GetX controller pattern, reactive state management using Rx observables, and lifecycle methods. It documents the AuthController for authentication flow and user state management, the ThemeController for theme switching and persistence, and supporting controllers for posts and products. It also covers initialization, cleanup, dependency injection via GetX Bindings, reactive state patterns, error handling, integration with domain-layer use cases, and performance/memory best practices.

## Project Structure
Controllers live under the app layer and are organized by feature:
- Authentication: AuthController
- Theme: ThemeController
- Settings: SettingsController
- Posts: PostController
- Products: ProductController

Bindings define dependency injection for controllers and their dependencies. The main entry point initializes storage and the ThemeController before launching the app.

```mermaid
graph TB
subgraph "App Layer"
AC["AuthController"]
TC["ThemeController"]
SC["SettingsController"]
PC["PostController"]
PrC["ProductController"]
end
subgraph "Domain Layer"
LU["LoginUseCase"]
PU["GetPostsUseCase"]
PrU["GetProductsUseCase"]
EUser["User Entity"]
end
subgraph "Bindings"
AB["AuthBinding"]
IB["InitialBinding"]
PB["PostBinding"]
PrB["ProductBinding"]
end
AC --> LU
SC --> AC
SC --> TC
PC --> PU
PrC --> PrU
LU --> EUser
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L7-L54)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L38)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L34)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L34)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L18)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L6-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L6-L28)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L38)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L34)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L34)

## Core Components
- GetX controllers extend GetxController and expose observable state via Rx fields. They implement lifecycle hooks onInit and onClose for initialization and cleanup.
- Reactive state is declared using .obs for scalars and .obs for collections, and getters expose current values to views.
- Domain integration happens via use cases injected through dependency injection bindings.

Key patterns:
- Observable state: _field.obs for reactive variables.
- Lifecycle: onInit to initialize and fetch data; onClose to dispose resources.
- Error handling: fold Either results to set errorMessage and update loading states.
- Navigation: Get.offAllNamed for route transitions after successful actions.

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L7-L54)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)

## Architecture Overview
The Controller layer orchestrates UI state, user interactions, and domain operations. Controllers depend on use cases, which encapsulate business logic and call repositories. Observables propagate state changes to widgets automatically.

```mermaid
sequenceDiagram
participant UI as "UI Widget"
participant AC as "AuthController"
participant LU as "LoginUseCase"
participant Repo as "AuthRepository"
participant Storage as "GetStorage"
UI->>AC : "login()"
AC->>AC : "validate form"
AC->>LU : "call(username,password)"
LU->>Repo : "login(username,password)"
Repo->>Storage : "persist tokens (conceptual)"
Repo-->>LU : "Either<Failure,User>"
LU-->>AC : "Either<Failure,User>"
AC->>AC : "fold -> set user/isLoggedIn or errorMessage"
AC-->>UI : "reactive state updates"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

## Detailed Component Analysis

### AuthController
Responsibilities:
- Manage login form state, validation, and submission.
- Track loading, error messages, and user login state.
- Persist and manage user session via repository and storage.
- Toggle password visibility.

Reactive state:
- _isLoading, _errorMessage, _isLoggedIn, _user, _isPasswordVisible.
- Exposes getters for UI consumption.

Lifecycle:
- onInit checks auth status.
- onClose disposes text controllers.

Validation:
- validateUsername and validatePassword return null for valid input or localized error messages.

Integration:
- Uses LoginUseCase for authentication.
- Navigates on success using Get.offAllNamed.

Error handling:
- fold Either to set errorMessage and toggle loading off.
- Clears user on logout.

```mermaid
flowchart TD
Start(["login()"]) --> Validate["Form Validation"]
Validate --> Valid{"Valid?"}
Valid -- "No" --> EndNo(["Exit"])
Valid -- "Yes" --> SetLoading["Set Loading True"]
SetLoading --> CallUseCase["Call LoginUseCase"]
CallUseCase --> Result{"Either Failure or User"}
Result --> |Failure| SetError["Set ErrorMessage<br/>Set Loading False"]
Result --> |Success| SetUser["Set User & IsLoggedIn<br/>Set Loading False<br/>Navigate"]
SetError --> End(["Done"])
SetUser --> End
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L18)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

### ThemeController
Responsibilities:
- Load persisted theme preference on startup.
- Toggle between light and dark themes.
- Persist theme selection to storage.
- Notify UI via Get.changeThemeMode.

Reactive state:
- _themeMode observable.

Lifecycle:
- onInit loads saved theme.

Persistence:
- Reads/writes themeKey from GetStorage.

```mermaid
sequenceDiagram
participant App as "App Startup"
participant TC as "ThemeController"
participant Storage as "GetStorage"
App->>TC : "onInit()"
TC->>Storage : "read(themeKey)"
Storage-->>TC : "themeString"
TC->>TC : "set _themeMode"
TC->>App : "Get.changeThemeMode(mode)"
App-->>App : "UI updates to selected theme"
```

**Diagram sources**
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L15-L28)

**Section sources**
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)
- [main.dart](file://lib/main.dart#L10-L28)

### SettingsController
Responsibilities:
- Expose current user and theme mode.
- Toggle theme via ThemeController.
- Logout via AuthRepository and clear user in AuthController.
- Show snackbar on logout failure.

Reactive state:
- _isLoading, _isLoggingOut.

Integration:
- Depends on ThemeController and AuthController for state.
- Calls AuthRepository.logout.

```mermaid
sequenceDiagram
participant UI as "Settings UI"
participant SC as "SettingsController"
participant TC as "ThemeController"
participant AR as "AuthRepository"
participant AC as "AuthController"
UI->>SC : "toggleTheme()"
SC->>TC : "toggleTheme()"
TC-->>SC : "update theme"
UI->>SC : "logout()"
SC->>AR : "logout()"
AR-->>SC : "Either<Failure,_> or Success"
alt Failure
SC->>SC : "show snackbar"
else Success
SC->>AC : "clearUser()"
SC-->>UI : "navigate to login"
end
```

**Diagram sources**
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L32-L52)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L30-L40)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L88-L93)

**Section sources**
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L7-L54)

### PostController
Responsibilities:
- Fetch paginated posts with loading and error states.
- Load more posts incrementally.
- Refresh and retry mechanisms.

Reactive state:
- _posts, _isLoading, _isLoadingMore, _errorMessage, _hasMore, _currentSkip.

Integration:
- Uses GetPostsUseCase for fetching posts.

```mermaid
flowchart TD
Init(["onInit -> loadPosts"]) --> Fetch["Call GetPostsUseCase(limit,skip)"]
Fetch --> Result{"Either Failure or Posts"}
Result --> |Failure| SetErr["Set ErrorMessage<br/>Set Loading False"]
Result --> |Success| UpdateState["Replace posts<br/>Update skip & hasMore<br/>Set Loading False"]
UpdateState --> End(["Ready"])
SetErr --> End
```

**Diagram sources**
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L32-L55)

**Section sources**
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L11-L16)

### ProductController
Responsibilities:
- Similar to PostController but for products.

Reactive state:
- _products, _isLoading, _isLoadingMore, _errorMessage, _hasMore, _currentSkip.

Integration:
- Uses GetProductsUseCase for fetching products.

**Section sources**
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L11-L16)

## Dependency Analysis
Controllers rely on use cases and repositories. Bindings register lazy dependencies so controllers receive their dependencies via Get.find. The main entry point initializes ThemeController and storage.

```mermaid
graph LR
MC["main.dart"] --> TC["ThemeController"]
MC --> App["MyApp"]
IB["InitialBinding"] --> TC
IB --> AC["AuthController"]
IB --> PC["PostController"]
IB --> PrC["ProductController"]
IB --> SC["SettingsController"]
AB["AuthBinding"] --> AC
PB["PostBinding"] --> PC
PrB["ProductBinding"] --> PrC
AC --> LU["LoginUseCase"]
PC --> PU["GetPostsUseCase"]
PrC --> PrU["GetProductsUseCase"]
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L38)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L34)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L34)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L38)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L34)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L34)

## Performance Considerations
- Prefer lazy initialization via Get.lazyPut to avoid unnecessary allocations until dependencies are needed.
- Use separate loading flags for initial load and pagination to prevent redundant network calls.
- Clear or reset state appropriately on refresh to avoid stale data accumulation.
- Dispose of controllers and text controllers in onClose to prevent leaks.
- Avoid frequent UI rebuilds by updating only necessary observables and batching state changes where appropriate.
- Debounce or throttle rapid UI interactions (e.g., repeated taps) to reduce repeated calls.

## Troubleshooting Guide
Common issues and remedies:
- Form validation errors: Ensure validateUsername and validatePassword return null for valid input and appropriate messages otherwise.
- Navigation after login/logout: Confirm Get.offAllNamed routes exist and are reachable.
- Theme not persisting: Verify themeKey exists in GetStorage and _loadTheme reads it during onInit.
- Memory leaks: Ensure onClose disposes controllers and clears listeners.
- Error surfacing: Use fold to set errorMessage and display user-friendly messages.

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L115)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L15-L40)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L32-L52)

## Conclusion
The Controller layer leverages GetX’s reactive paradigm to deliver responsive UIs with minimal boilerplate. Controllers encapsulate state, integrate with domain use cases, and coordinate navigation and persistence. Proper lifecycle management, dependency injection via Bindings, and disciplined error handling ensure maintainable and performant code. Adopting the patterns documented here will help scale the controller layer effectively across features.