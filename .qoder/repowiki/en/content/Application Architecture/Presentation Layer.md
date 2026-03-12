# Presentation Layer

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_routes.dart](file://lib/app/routes/app_routes.dart)
- [app_pages.dart](file://lib/app/routes/app_pages.dart)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart)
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
This document explains the Presentation Layer of the Taghyeer Task application. It focuses on how the layer manages user interface logic, reactive state through GetX controllers, and navigation coordination. It also documents the controller architecture, reactive state management patterns, dependency injection via GetX bindings, route management, and theme controller implementation. The goal is to clarify how the presentation layer keeps separation from business logic and data access concerns while enabling responsive UIs and smooth navigation.

## Project Structure
The presentation layer is organized by feature screens under a dedicated folder and supported by controllers located under the app/controllers directory. Routing constants and page definitions live under app/routes, and theme management is centralized in app/theme.

```mermaid
graph TB
subgraph "Presentation Layer"
A["presentation/screens/auth/LoginScreen"]
B["presentation/screens/main/MainScreen"]
C["presentation/screens/products/ProductsScreen"]
D["presentation/screens/posts/PostsScreen"]
E["presentation/screens/settings/SettingsScreen"]
end
subgraph "Controllers"
F["app/controllers/AuthController"]
G["app/controllers/ProductController"]
H["app/controllers/PostController"]
I["app/controllers/SettingsController"]
end
subgraph "Routing & Theme"
J["app/routes/app_routes.dart"]
K["app/routes/app_pages.dart"]
L["app/theme/theme_controller.dart"]
end
A --> F
B --> G
B --> H
B --> I
C --> G
D --> H
E --> I
I --> L
F --> J
G --> J
H --> J
I --> J
A --> J
B --> J
C --> J
D --> J
E --> J
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L1-L251)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L1-L225)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart#L1-L258)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L1-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L1-L54)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)

**Section sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L1-L251)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L1-L225)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart#L1-L258)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L1-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L1-L54)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)

## Core Components
- Controllers: Each screen binds to a GetX controller that encapsulates state and business logic for that feature. Controllers expose observable state and methods to mutate it.
- Screens: Stateless widgets that render UI based on controller state and trigger controller actions. They use GetView<T> or StatefulWidget depending on needs.
- Routing: Named routes are defined centrally and pages are registered for navigation.
- Theme: Centralized theme controller manages theme mode persistence and updates the UI theme dynamically.

Key responsibilities:
- State management: Reactive observables drive UI updates automatically.
- Navigation: Named routes coordinate navigation across screens.
- Dependency injection: Controllers are instantiated and retrieved via GetX bindings.
- Theme: Persistent theme mode with runtime switching.

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L7-L54)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L164)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L10-L251)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L9-L225)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart#L6-L258)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)

## Architecture Overview
The presentation layer follows a layered pattern:
- UI layer: Screens render based on controller state.
- State layer: GetX controllers manage state and expose getters/setters for UI.
- Navigation layer: Routes define named destinations and pages.
- Theme layer: ThemeController persists and applies theme mode.

```mermaid
graph TB
UI_Login["LoginScreen<br/>renders form + state"] --> C_Login["AuthController<br/>observable state + actions"]
UI_Main["MainScreen<br/>bottom nav + IndexedStack"] --> C_Products["ProductController"]
UI_Main --> C_Posts["PostController"]
UI_Main --> C_Settings["SettingsController"]
UI_Products["ProductsScreen<br/>list + loading/error/empty"] --> C_Products
UI_Posts["PostsScreen<br/>list + loading/error/empty"] --> C_Posts
UI_Settings["SettingsScreen<br/>profile + theme + logout"] --> C_Settings
C_Settings --> TC["ThemeController<br/>persist + switch theme"]
C_Login --> R["AppRoutes<br/>named routes"]
C_Products --> R
C_Posts --> R
C_Settings --> R
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L10-L70)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L10-L251)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L9-L225)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart#L6-L258)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L7-L54)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)

## Detailed Component Analysis

### Authentication Screen and Controller
- Screen responsibilities:
  - Renders login form with username and password fields.
  - Displays error messages reactively.
  - Shows loading indicator during login.
  - Provides demo credentials hint.
- Controller responsibilities:
  - Manages isLoading, errorMessage, isLoggedIn, user.
  - Exposes text controllers and form key.
  - Toggles password visibility.
  - Validates inputs and triggers login use case.
  - Navigates on successful login.

```mermaid
sequenceDiagram
participant U as "User"
participant S as "LoginScreen"
participant C as "AuthController"
participant UC as "LoginUseCase"
U->>S : "Submit login form"
S->>C : "login()"
C->>C : "validate form"
C->>UC : "execute(username,password)"
UC-->>C : "Result(success/failure)"
alt "Success"
C->>C : "set user + isLoggedIn"
C-->>S : "navigate to /main"
else "Failure"
C->>C : "set errorMessage"
end
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L54-L155)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)

**Section sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

### Main Screen and Bottom Navigation
- Maintains current tab index and renders screens via IndexedStack.
- Initializes controllers on startup to ensure availability across tabs.
- Uses NavigationBar for tab selection.

```mermaid
flowchart TD
Start(["MainScreen init"]) --> InitControllers["Get.find controllers"]
InitControllers --> RenderTabs["Render IndexedStack with Products/Posts/Settings"]
RenderTabs --> OnSelect{"Tab Selected?"}
OnSelect --> |Yes| UpdateIndex["setState(index)"]
UpdateIndex --> RenderTabs
OnSelect --> |No| Idle["Idle"]
```

**Diagram sources**
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L17-L33)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L36-L68)

**Section sources**
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)

### Products Screen and Controller
- Screen responsibilities:
  - Renders shimmer placeholders while loading.
  - Shows error UI with retry action.
  - Displays empty state with refresh action.
  - Builds list with infinite scroll loading indicator.
  - Navigates to product detail on tap.
- Controller responsibilities:
  - Manages products list, loading flags, error message, pagination state.
  - Loads initial batch, loads more on scroll, refreshes data.
  - Exposes getters for UI to observe state.

```mermaid
sequenceDiagram
participant U as "User"
participant S as "ProductsScreen"
participant C as "ProductController"
participant UC as "GetProductsUseCase"
U->>S : "Pull to refresh"
S->>C : "refreshProducts()"
C->>C : "clear list"
C->>UC : "load(limit, skip=initial)"
UC-->>C : "Result(list)"
C-->>S : "UI updates with new list"
U->>S : "Scroll to bottom"
S->>C : "loadMoreProducts()"
C->>UC : "load(limit, skip=currentSkip)"
UC-->>C : "Result(newItems)"
C-->>S : "append items + hide loading"
```

**Diagram sources**
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L14-L54)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L145-L250)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L32-L92)

**Section sources**
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L1-L251)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L1-L94)

### Posts Screen and Controller
- Screen responsibilities:
  - Mirrors ProductsScreen UX patterns for posts.
  - Uses shimmer, error, empty states, and infinite scroll.
  - Navigates to post detail on tap.
- Controller responsibilities:
  - Same pagination and state management as ProductController.

```mermaid
flowchart TD
A["Observe controller.state"] --> B{"isLoading && empty?"}
B --> |Yes| C["Show shimmer placeholders"]
B --> |No| D{"errorMessage && empty?"}
D --> |Yes| E["Show error + retry"]
D --> |No| F{"posts empty?"}
F --> |Yes| G["Show empty + refresh"]
F --> |No| H["ListView.builder with loadMore on scroll"]
```

**Diagram sources**
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L15-L54)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L32-L92)

**Section sources**
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L1-L225)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)

### Settings Screen and Controller
- Screen responsibilities:
  - Displays user info card with avatar fallback.
  - Provides theme toggle with dynamic icon/text.
  - Offers logout action with confirmation dialog and progress indicator.
- Controller responsibilities:
  - Delegates theme toggling to ThemeController.
  - Uses AuthRepository to log out and clears user state.
  - Navigates to login on success.

```mermaid
sequenceDiagram
participant U as "User"
participant S as "SettingsScreen"
participant C as "SettingsController"
participant AR as "AuthRepository"
participant AC as "AuthController"
participant TC as "ThemeController"
U->>S : "Tap Dark Mode switch"
S->>C : "toggleTheme()"
C->>TC : "toggleTheme()"
TC-->>S : "UI theme updated"
U->>S : "Tap Logout"
S->>C : "logout()"
C->>AR : "logout()"
AR-->>C : "Result(success/failure)"
alt "Success"
C->>AC : "clearUser()"
C-->>S : "navigate to /login"
else "Failure"
C-->>S : "show snackbar error"
end
```

**Diagram sources**
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart#L155-L231)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L28-L52)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L30-L48)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L83-L93)

**Section sources**
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart#L1-L258)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L1-L54)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

### Theme Controller
- Responsibilities:
  - Persists theme mode in storage.
  - Loads saved theme on initialization.
  - Toggles between light/dark modes.
  - Applies theme mode to the app and notifies observers.

```mermaid
classDiagram
class ThemeController {
+ThemeMode themeMode
+bool isDarkMode
+onInit()
+toggleTheme()
+setTheme(mode)
-_loadTheme()
}
```

**Diagram sources**
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)

**Section sources**
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)

### Navigation and Routing
- Route constants define named destinations.
- Pages registration maps routes to screens.
- Programmatic navigation uses named routes for type safety.

```mermaid
sequenceDiagram
participant M as "main.dart"
participant GA as "GetMaterialApp"
participant AP as "AppPages"
participant LR as "LoginScreen"
participant MS as "MainScreen"
M->>M : "initialize GetStorage"
M->>GA : "runApp with initialRoute"
GA->>AP : "getPages"
AP-->>GA : "pages list"
GA->>LR : "route '/login'"
GA->>MS : "route '/main'"
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [main.dart](file://lib/main.dart#L1-L54)

## Dependency Analysis
- Controllers depend on domain use cases and repositories for business logic.
- Screens depend on controllers for state and actions.
- SettingsController composes ThemeController and AuthController for cross-feature state.
- ThemeController depends on storage for persistence.

```mermaid
graph LR
AC["AuthController"] --> LU["LoginUseCase"]
PC["ProductController"] --> GP["GetProductsUseCase"]
HC["PostController"] --> GP2["GetPostsUseCase"]
SC["SettingsController"] --> AR["AuthRepository"]
SC --> TC["ThemeController"]
SC --> AC
UI["Screens"] --> AC
UI --> PC
UI --> HC
UI --> SC
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L7-L8)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L7-L8)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L7-L8)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L8-L10)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L1-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart#L1-L54)

## Performance Considerations
- Reactive rendering: Using Obx and getters minimizes rebuild scope and improves responsiveness.
- Pagination: Controllers track loading flags and “hasMore” to avoid redundant requests.
- Lazy initialization: Controllers initialize on demand to reduce startup overhead.
- Infinite scroll: Scroll listeners trigger load-more only when needed.
- Theme switching: ThemeController persists and applies theme efficiently without global rebuilds.

## Troubleshooting Guide
Common issues and resolutions:
- UI not updating after state change:
  - Ensure observables are used (e.g., .obs) and getters are accessed in Obx.
  - Verify controller.update() is called if manual updates are needed.
- Navigation not working:
  - Confirm route names match constants and pages are registered.
  - Use named routes for navigation to avoid hard-coded paths.
- Theme not persisting:
  - Check storage key and ensure ThemeController is initialized early.
  - Verify theme mode is applied in GetMaterialApp.
- Login errors:
  - Inspect errorMessage propagation and ensure failure handling sets error state.
  - Validate form validation before invoking login.

**Section sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L106-L134)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L81)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L28)
- [main.dart](file://lib/main.dart#L16-L27)

## Conclusion
The presentation layer leverages GetX for reactive state management, clean separation of concerns, and efficient UI updates. Controllers encapsulate business logic and state transitions, while screens remain declarative and focused on rendering. Navigation is centralized via named routes, and theme management is persistent and dynamic. This architecture ensures maintainability, testability, and a responsive user experience.