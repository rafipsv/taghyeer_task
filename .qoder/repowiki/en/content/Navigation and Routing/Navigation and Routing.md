# Navigation and Routing

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_routes.dart](file://lib/app/routes/app_routes.dart)
- [app_pages.dart](file://lib/app/routes/app_pages.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart)
- [product_detail_screen.dart](file://lib/presentation/screens/products/product_detail_screen.dart)
- [post_detail_screen.dart](file://lib/presentation/screens/posts/post_detail_screen.dart)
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
This document explains the Navigation and Routing system built with GetX in the application. It covers type-safe routing via named routes, route configuration patterns, dependency injection bindings, page definitions, navigation patterns, parameter passing, automatic dependency injection, lazy loading, route guards, programmatic navigation, deep linking support, navigation state management, best practices, performance considerations, and integration with the overall architecture.

## Project Structure
The navigation stack is initialized at the application entry point and configured with a set of named routes. Each route maps to a screen and optionally to a Binding for dependency injection. Controllers are injected lazily and scoped per route to optimize memory and lifecycle.

```mermaid
graph TB
A["main.dart<br/>Initialize GetStorage, ThemeController<br/>Configure GetMaterialApp with initialRoute and getPages"] --> B["app_pages.dart<br/>Define GetPage list with name, page, optional binding"]
B --> C["app_routes.dart<br/>Static named route constants"]
A --> D["presentation/screens/*<br/>Screens mapped by GetPage.page"]
A --> E["app/bindings/*<br/>Bindings mapped by GetPage.binding"]
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)

## Core Components
- Route definitions: Named routes are centralized in a constants-like class for type safety and reuse.
- Page registry: A single list of GetPage entries defines all routes, their widgets, and optional bindings.
- Dependency injection: Bindings encapsulate lazy instantiation of controllers, repositories, datasources, and core services.
- Navigation: Programmatic navigation uses named routes; initial route selection depends on authentication state.

Key responsibilities:
- Type-safe routing: Route names are constants, preventing typos and enabling refactor-safe navigation.
- Automatic DI: Bindings register lazy factories so dependencies are created on first access.
- Lifecycle-aware controllers: Controllers are scoped to pages and disposed automatically when the route is removed.
- Initial route selection: Authentication state determines the first screen shown.

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [main.dart](file://lib/main.dart#L10-L28)

## Architecture Overview
The navigation architecture integrates three layers:
- Presentation layer: Screens render UI and trigger navigation.
- Domain/Controller layer: Controllers orchestrate business logic and coordinate navigation after actions.
- Infrastructure layer: Bindings inject dependencies lazily and manage their lifecycles.

```mermaid
graph TB
subgraph "Presentation Layer"
LS["LoginScreen"]
MS["MainScreen"]
PS["ProductsScreen"]
PDS["PostsScreen"]
SS["SettingsScreen"]
end
subgraph "Controller Layer"
AC["AuthController"]
PC["PostController"]
end
subgraph "Infrastructure Layer"
IB["InitialBinding"]
AB["AuthBinding"]
PB["PostBinding"]
PrB["ProductBinding"]
end
subgraph "Routing"
AR["AppRoutes"]
AP["AppPages"]
end
LS --> AC
AC --> |"named route"| MS
MS --> PC
PDS --> PC
AP --> AR
AP --> LS
AP --> MS
AP --> PS
AP --> PDS
AP --> SS
AP --> IB
AP --> AB
AP --> PB
AP --> PrB
```

**Diagram sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L59-L82)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L32-L55)

## Detailed Component Analysis

### Route Definitions and Page Registry
- Route names are defined as static constants for type safety and centralized maintenance.
- Each GetPage specifies:
  - name: The route path.
  - page: A builder returning the screen widget.
  - binding: Optional Binding to inject dependencies when the route is accessed.

```mermaid
classDiagram
class AppRoutes {
+String login
+String main
+String products
+String productDetail
+String posts
+String postDetail
+String settings
}
class AppPages {
+GetPage[] pages
}
class GetPage {
+String name
+page()
+Binding binding
}
AppPages --> GetPage : "contains"
GetPage --> AppRoutes : "uses name"
```

**Diagram sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)

### Dependency Injection Bindings
- Bindings extend GetX’s Bindings and override dependencies to register lazy factories.
- Lazy injection ensures:
  - Dependencies are created only when needed.
  - Singletons are reused across the app.
  - Controllers are disposed when their route is removed.

```mermaid
classDiagram
class Bindings {
+dependencies()
}
class InitialBinding {
+dependencies()
}
class AuthBinding {
+dependencies()
}
class PostBinding {
+dependencies()
}
class ProductBinding {
+dependencies()
}
Bindings <|-- InitialBinding
Bindings <|-- AuthBinding
Bindings <|-- PostBinding
Bindings <|-- ProductBinding
```

**Diagram sources**
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)

**Section sources**
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)

### Navigation Patterns and Programmatic Navigation
- Programmatic navigation uses named routes:
  - Navigate to a named route.
  - Replace all previous screens with a named route.
  - Pop to a named route.
- Example pattern:
  - On successful login, replace all routes with the main route.
  - On error, keep current screen and update observable state.

```mermaid
sequenceDiagram
participant UI as "LoginScreen"
participant Ctrl as "AuthController"
participant Router as "GetX Router"
UI->>Ctrl : "login()"
Ctrl->>Ctrl : "invoke LoginUseCase"
Ctrl->>Router : "offAllNamed('/main')"
Router-->>UI : "Navigate to MainScreen"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L59-L82)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L59-L82)

### Parameter Passing Between Screens
- Parameters can be passed during navigation using GetPageRoute parameters or controller state.
- Recommended approaches:
  - Pass minimal data via route arguments.
  - Prefer controller state for complex data to avoid tight coupling.
  - Use observable state in controllers for reactive updates.

[No sources needed since this section provides general guidance]

### Route Guards and Authentication Flow
- Initial route selection is determined by authentication state at startup.
- After login, replace all routes to prevent returning to the login screen via back navigation.
- Route guards can be implemented by checking controller state before navigating.

```mermaid
flowchart TD
Start(["App Start"]) --> CheckAuth["Check stored user"]
CheckAuth --> |Found| SetMain["Set initialRoute to /main"]
CheckAuth --> |Not Found| SetLogin["Set initialRoute to /login"]
SetMain --> RunApp["Run GetMaterialApp"]
SetLogin --> RunApp
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L19-L27)

**Section sources**
- [main.dart](file://lib/main.dart#L19-L27)

### Deep Linking Support
- Deep linking can be integrated by configuring GetMaterialApp to handle incoming URLs and mapping them to named routes.
- Recommended steps:
  - Register a deep link handler in GetMaterialApp.
  - Parse the URL and navigate to the appropriate named route.
  - Handle malformed or unsupported links gracefully.

[No sources needed since this section provides general guidance]

### Navigation State Management
- Controllers manage navigation-related state:
  - Loading indicators, error messages, and user session state.
  - Reactive updates propagate to screens via GetX observables.
- Best practices:
  - Keep navigation state in controllers, not in screens.
  - Clear temporary state when leaving a route.
  - Use Get.resetApp() or route-specific resets when necessary.

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L12-L50)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L11-L30)

### Screen Implementations and Route Mapping
- Each screen corresponds to a GetPage entry:
  - LoginScreen mapped to /login.
  - MainScreen mapped to /main.
  - ProductsScreen mapped to /products.
  - PostsScreen mapped to /posts.
  - SettingsScreen mapped to /settings.
- Some routes include a dedicated binding for scoped dependencies.

```mermaid
graph LR
R1["/login"] --> S1["LoginScreen"]
R2["/main"] --> S2["MainScreen"]
R3["/products"] --> S3["ProductsScreen"]
R4["/posts"] --> S4["PostsScreen"]
R5["/settings"] --> S5["SettingsScreen"]
```

**Diagram sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)

## Dependency Analysis
- Coupling:
  - Screens depend on controllers via Get.find() or bindings.
  - Controllers depend on use cases and repositories registered in bindings.
- Cohesion:
  - Bindings encapsulate creation of related dependencies.
  - Controllers encapsulate UI logic and navigation decisions.
- External dependencies:
  - GetX handles routing, state, and DI.
  - GetStorage persists authentication state.
  - Dio and Connectivity are provided via lazy injection.

```mermaid
graph TB
AP["AppPages"] --> GP["GetPage[]"]
GP --> SCR["Screens"]
GP --> BD["Bindings"]
BD --> CTRL["Controllers"]
CTRL --> USE["UseCases"]
USE --> REP["Repositories"]
REP --> DS["DataSources"]
```

**Diagram sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)

## Performance Considerations
- Lazy loading:
  - Use Get.lazyPut to defer instantiation until dependencies are needed.
  - Avoid heavy initialization in constructors; rely on lazy factories.
- Memory management:
  - Controllers are disposed when routes are removed; ensure no retained references outside controllers.
  - Avoid holding large objects in controllers; prefer paginated or streaming data.
- Navigation efficiency:
  - Prefer replacing routes when transitioning from login to main to avoid redundant stacks.
  - Minimize rebuilds by using focused observables and keys.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Navigation does not occur:
  - Verify the named route exists in AppRoutes and is registered in AppPages.
  - Ensure the binding is attached to the target route if it requires dependencies.
- Authentication loop:
  - Confirm initial route selection logic reads the correct storage key.
  - Ensure login success triggers offAllNamed to the main route.
- Dependency not found:
  - Check that the binding registers the dependency via lazyPut.
  - Confirm the controller requests the dependency via Get.find().

**Section sources**
- [main.dart](file://lib/main.dart#L19-L27)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L79-L81)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)

## Conclusion
The application employs a clean, type-safe navigation system powered by GetX. Routes are defined centrally, pages are registered once, and dependencies are injected lazily via Bindings. Controllers orchestrate navigation and state, while screens remain thin and reactive. Following the patterns outlined here ensures maintainable, performant navigation that scales with the application.