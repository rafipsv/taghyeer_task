# Route Configuration

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_routes.dart](file://lib/app/routes/app_routes.dart)
- [app_pages.dart](file://lib/app/routes/app_pages.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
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
This document explains the route configuration system used by the application. It focuses on how route names are defined as constants, how pages are registered using GetPage objects, and how routes map to screen widgets. It also covers how routes are accessed throughout the app, best practices for naming, and how to add or modify routes safely. Where applicable, it references the actual source files that implement the routing system.

## Project Structure
The routing system is organized under the app/routes directory and integrates with the presentation layer via GetPage registrations. The main entry point configures the initial route and registers all pages with the router.

```mermaid
graph TB
subgraph "Application Entry"
MAIN["lib/main.dart<br/>Configures GetMaterialApp"]
end
subgraph "Routing Layer"
ROUTES["lib/app/routes/app_routes.dart<br/>Route name constants"]
PAGES["lib/app/routes/app_pages.dart<br/>GetPage registrations"]
end
subgraph "Presentation Screens"
LOGIN["lib/presentation/screens/auth/login_screen.dart"]
MAINSCR["lib/presentation/screens/main/main_screen.dart"]
PRODUCTS["lib/presentation/screens/products/products_screen.dart"]
POSTS["lib/presentation/screens/posts/posts_screen.dart"]
end
MAIN --> ROUTES
MAIN --> PAGES
PAGES --> LOGIN
PAGES --> MAINSCR
PAGES --> PRODUCTS
PAGES --> POSTS
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L1-L54)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L140-L251)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L140-L225)

**Section sources**
- [main.dart](file://lib/main.dart#L1-L54)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)

## Core Components
- AppRoutes: Defines all route names as static constants. These constants are used to register pages and to navigate programmatically.
- AppPages: Holds a static list of GetPage entries. Each GetPage maps a route name to a screen widget and optionally to a binding for dependency injection.

Key responsibilities:
- AppRoutes centralizes route identifiers to avoid magic strings and ensure consistency across navigation calls.
- AppPages centralizes page registration so the router knows which screen to render for each route and how to initialize dependencies.

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)

## Architecture Overview
The routing architecture uses a constant-driven approach with GetPage registrations. The main entry point sets the initial route and passes the pages list to the router. Screens are organized under presentation/screens and are mapped to routes via AppPages.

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
class GetPage {
+String name
+page() Widget
+binding Binding
}
class AppPages {
+GetPage[] pages
}
class MyApp {
+String initialRoute
+ThemeController themeController
}
AppPages --> GetPage : "contains"
MyApp --> AppPages : "uses pages"
GetPage --> AppRoutes : "uses name"
```

**Diagram sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [main.dart](file://lib/main.dart#L30-L53)

## Detailed Component Analysis

### AppRoutes: Route Names as Constants
- Purpose: Provide a single source of truth for route identifiers.
- Usage: Used as the name field in GetPage entries and for programmatic navigation.
- Organization: Routes are grouped by feature (authentication, main dashboard, products, posts, settings).

Best practices derived from usage:
- Keep route names concise and descriptive.
- Prefer plural nouns for lists and singular for details.
- Use consistent naming across constants and page registrations.

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)

### AppPages: GetPage Registrations and Screen Mapping
- Registration pattern: Each GetPage specifies:
  - name: The route identifier from AppRoutes.
  - page: A factory that returns the screen widget.
  - binding: Optional dependency injection binding for the route.
- Screen mapping: Each route maps to a specific screen widget located under presentation/screens.

Current registrations:
- Login route maps to LoginScreen and uses AuthBinding.
- Main route maps to MainScreen and uses InitialBinding.
- Products route maps to ProductsScreen and uses ProductBinding.
- Posts route maps to PostsScreen and uses PostBinding.
- Settings route maps to SettingsScreen without an explicit binding.

```mermaid
sequenceDiagram
participant Main as "MyApp (main.dart)"
participant Router as "GetMaterialApp"
participant Pages as "AppPages.pages"
participant Login as "LoginScreen"
participant MainScr as "MainScreen"
Main->>Router : "Set initialRoute and getPages"
Router->>Pages : "Load pages list"
Router->>Login : "Render on /login"
Router->>MainScr : "Render on /main"
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L42-L51)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L163)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L10-L69)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L163)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L10-L69)

### Relationship Between Route Names and Screen Widgets
- Route-to-screen mapping is explicit in AppPages:
  - AppRoutes.login -> LoginScreen
  - AppRoutes.main -> MainScreen
  - AppRoutes.products -> ProductsScreen
  - AppRoutes.posts -> PostsScreen
  - AppRoutes.settings -> SettingsScreen
- Programmatic navigation in the app uses Get.to(...) to open new screens without parameters.

Note: There are no route parameters or URL pattern definitions in the current codebase. Navigation relies on widget constructors for passing data.

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L149-L151)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L148-L150)

### Adding a New Route
Steps to add a new route safely:
1. Define a new route constant in AppRoutes.
2. Create the corresponding screen widget under presentation/screens.
3. Add a new GetPage entry in AppPages with:
   - name set to the new AppRoutes constant
   - page returning the new screen widget
   - binding if the screen requires dependency injection
4. If needed, update the initial route selection logic in main.dart to use the new route.

Example references:
- Route constants: [app_routes.dart](file://lib/app/routes/app_routes.dart#L4-L11)
- Page registration pattern: [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- Initial route selection: [main.dart](file://lib/main.dart#L20-L27)

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [main.dart](file://lib/main.dart#L20-L27)

### Modifying an Existing Route
To modify an existing route:
- Update the route constant in AppRoutes if the path needs to change.
- Update the GetPage.name in AppPages to match the new constant.
- Verify all navigation calls that reference the old constant are updated.
- If changing the screen, ensure the new widget is registered in AppPages and any required binding is attached.

Example references:
- Route constants: [app_routes.dart](file://lib/app/routes/app_routes.dart#L4-L11)
- Page registration: [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)

### Route Parameter Handling and URL Patterns
- Current implementation does not define route parameters or URL patterns.
- Data is passed to destination screens via widget constructors during navigation.
- Example usage: navigating to a detail screen by passing an object to the constructor.

References:
- Passing data to ProductDetailScreen: [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L149-L151)
- Passing data to PostDetailScreen: [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L148-L150)

**Section sources**
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L149-L151)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L148-L150)

### Best Practices for Route Naming Conventions
- Use lowercase with forward slashes for route paths.
- Prefer nouns for resource routes (/products, /posts).
- Use hyphens or underscores consistently within segments if needed.
- Keep route names short but descriptive.
- Group related routes under a common namespace conceptually (e.g., product and post lists).

Derived from the current constants:
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L4-L11)

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)

## Dependency Analysis
- main.dart depends on AppRoutes for initial route selection and on AppPages for page registration.
- AppPages depends on AppRoutes for route names and on screen widgets for rendering.
- Screens depend on controllers and bindings for state and DI.

```mermaid
graph LR
MAIN["lib/main.dart"] --> ROUTES["lib/app/routes/app_routes.dart"]
MAIN --> PAGES["lib/app/routes/app_pages.dart"]
PAGES --> LOGIN["lib/presentation/screens/auth/login_screen.dart"]
PAGES --> MAINSCR["lib/presentation/screens/main/main_screen.dart"]
PAGES --> PRODUCTS["lib/presentation/screens/products/products_screen.dart"]
PAGES --> POSTS["lib/presentation/screens/posts/posts_screen.dart"]
ROUTES --> PAGES
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L1-L54)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart#L140-L251)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart#L140-L225)

**Section sources**
- [main.dart](file://lib/main.dart#L1-L54)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)

## Performance Considerations
- Using GetPage with lazy-loaded screens helps reduce startup overhead.
- Avoid deep nesting of nested navigators; keep navigation flat where possible.
- Minimize heavy work in page constructors; defer to controllers or bindings.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Symptom: App crashes or blank screen on route change.
  - Check that the route name in AppPages matches the constant in AppRoutes.
  - Verify the screen widget exists and is imported in AppPages.
- Symptom: Dependencies not injected in a screen.
  - Ensure the screen’s GetPage has a proper binding configured.
  - Confirm the binding initializes required dependencies.
- Symptom: Incorrect initial route on app start.
  - Review the initial route selection logic in main.dart and ensure it uses AppRoutes constants.

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [main.dart](file://lib/main.dart#L20-L27)

## Conclusion
The routing system uses a clean separation of concerns: route names as constants, explicit page registrations, and screen mappings. This approach improves maintainability and reduces errors. While the current implementation does not use route parameters or URL patterns, it leverages widget constructors for passing data. Following the outlined best practices ensures safe additions and modifications to the routing system.