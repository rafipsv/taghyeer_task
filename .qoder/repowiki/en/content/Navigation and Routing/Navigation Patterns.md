# Navigation Patterns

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
- [product_controller.dart](file://lib/app/controllers/product_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart)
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
This document explains the navigation patterns and techniques used in the application. It focuses on programmatic navigation methods (push, pop, replace), navigation with parameters, route guards, conditional navigation flows, and the integration between routing and dependency injection. It also covers deep linking, nested navigation, navigation state management, best practices, error handling, performance optimization, authentication integration, and screen transitions.

## Project Structure
The application uses a layered structure with routing, bindings, controllers, and screens:
- Routing is defined via named routes and page registration.
- Bindings encapsulate dependency injection for each route.
- Controllers manage UI state and navigation actions.
- Screens render UI and trigger navigation.

```mermaid
graph TB
subgraph "Entry Point"
MAIN["main.dart<br/>Initialize storage, theme, and GetMaterialApp"]
end
subgraph "Routing"
ROUTES["app_routes.dart<br/>Named route constants"]
PAGES["app_pages.dart<br/>GetPage registrations with bindings"]
end
subgraph "Bindings"
AUTHBIND["auth_binding.dart"]
INITBIND["initial_binding.dart"]
PRODBIND["product_binding.dart"]
POSTBIND["post_binding.dart"]
end
subgraph "Controllers"
AUTHCTRL["auth_controller.dart"]
PRODCTRL["product_controller.dart"]
POSTCTRL["post_controller.dart"]
end
subgraph "Screens"
LOGINS["login_screen.dart"]
MAINS["main_screen.dart"]
end
MAIN --> ROUTES
MAIN --> PAGES
PAGES --> AUTHBIND
PAGES --> INITBIND
PAGES --> PRODBIND
PAGES --> POSTBIND
AUTHBIND --> AUTHCTRL
INITBIND --> PRODCTRL
INITBIND --> POSTCTRL
PAGES --> LOGINS
PAGES --> MAINS
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L53)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L33)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L33)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L10-L70)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L53)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)

## Core Components
- Route definitions: Named constants define all navigable screens.
- Page registration: Each route maps to a screen and optional binding.
- Bindings: Lazy-loaded dependencies per route for DI.
- Controllers: Stateful logic for navigation actions and data.
- Screens: UI that triggers navigation and displays content.

Key navigation APIs used:
- Programmatic navigation: Named routes and off-the-stack navigation.
- Transitions: Global default transition configured at app level.
- Nested navigation: Bottom tabbed interface inside the main screen.

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L4-L11)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L33)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L33)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L17-L68)

## Architecture Overview
The navigation architecture combines named routes with dependency injection bindings. On app startup, the initial route is determined by authentication state. Each route’s binding lazily injects its dependencies when the route is accessed. Controllers orchestrate navigation actions and state updates.

```mermaid
sequenceDiagram
participant App as "MyApp (main.dart)"
participant Router as "GetMaterialApp"
participant Pages as "AppPages.pages"
participant Binding as "Route Binding"
participant Ctrl as "Controller"
participant Screen as "Screen"
App->>Router : "Configure initialRoute, getPages, defaultTransition"
Router->>Pages : "Resolve GetPage by name"
Pages-->>Router : "GetPage {page,binding}"
Router->>Binding : "Instantiate binding.dependencies()"
Binding-->>Ctrl : "Lazy-injected dependencies"
Router->>Screen : "Build page widget"
Screen->>Ctrl : "Invoke navigation action"
Ctrl->>Router : "Navigate to target route"
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L24-L51)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L78-L81)

## Detailed Component Analysis

### Programmatic Navigation Methods
- Push: Navigate to a new route while keeping the current route on the stack.
- Pop: Remove the current route from the stack and return to the previous route.
- Replace: Replace the current route with a new route.

Observed patterns in the codebase:
- Replace-all navigation after login replaces the entire backstack with the main route.
- Other navigation actions are not present in the analyzed files; typical push/pop would be handled via named routes and stacks.

```mermaid
sequenceDiagram
participant Login as "LoginScreen"
participant Auth as "AuthController"
participant Router as "GetMaterialApp"
participant Main as "MainScreen"
Login->>Auth : "login()"
Auth->>Auth : "Validate form"
Auth->>Auth : "Execute use case"
Auth-->>Login : "Success or Failure"
alt "Success"
Auth->>Router : "offAllNamed('/main')"
Router->>Main : "Build MainScreen"
else "Failure"
Auth-->>Login : "Set error message"
end
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L136-L155)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [main.dart](file://lib/main.dart#L24-L27)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L136-L155)

### Navigation with Parameters
- The codebase does not demonstrate passing parameters in route arguments.
- Typical parameter passing would involve named routes with parameters and retrieving them in the destination controller/screen.

Recommendation:
- Define routes with placeholders and pass parameters during navigation.
- Retrieve parameters in the destination controller using the router utilities.

[No sources needed since this section provides general guidance]

### Route Guards and Conditional Navigation
- Authentication-based guard: The initial route is chosen based on stored user data.
- After successful login, the backstack is replaced to prevent returning to the login screen.

```mermaid
flowchart TD
Start(["App Start"]) --> CheckUser["Read user from storage"]
CheckUser --> HasUser{"User exists?"}
HasUser --> |Yes| SetMain["Set initialRoute = '/main'"]
HasUser --> |No| SetLogin["Set initialRoute = '/login'"]
SetMain --> RunApp["Run GetMaterialApp"]
SetLogin --> RunApp
RunApp --> End(["App Ready"])
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L19-L27)

**Section sources**
- [main.dart](file://lib/main.dart#L19-L27)

### Conditional Navigation Flows
- On login success, the app navigates to the main screen and clears the backstack.
- On login failure, the error message is surfaced in the UI without navigating away.

```mermaid
flowchart TD
Enter(["Login Action"]) --> Validate["Validate form"]
Validate --> Valid{"Valid?"}
Valid --> |No| ShowError["Display error message"]
Valid --> |Yes| CallUseCase["Call LoginUseCase"]
CallUseCase --> Result{"Success?"}
Result --> |Yes| ReplaceStack["Replace backstack with '/main'"]
Result --> |No| ShowError
ReplaceStack --> Done(["Authenticated"])
ShowError --> Done
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L106-L134)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L106-L134)

### Integration Between Routing and Dependency Injection
- Each route registers a binding that lazy-injects its dependencies.
- The binding is instantiated when the route is navigated to.
- Controllers are constructed with injected dependencies and can trigger navigation.

```mermaid
classDiagram
class AppPages {
+pages : List
}
class GetPage {
+name : String
+page : Widget
+binding : Bindings
}
class Bindings {
+dependencies() void
}
class AuthBinding {
+dependencies() void
}
class InitialBinding {
+dependencies() void
}
class ProductBinding {
+dependencies() void
}
class PostBinding {
+dependencies() void
}
class AuthController
class ProductController
class PostController
AppPages --> GetPage : "registers"
GetPage --> AuthBinding : "uses"
GetPage --> InitialBinding : "uses"
GetPage --> ProductBinding : "uses"
GetPage --> PostBinding : "uses"
AuthBinding --> AuthController : "lazy-injected"
InitialBinding --> ProductController : "lazy-injected"
InitialBinding --> PostController : "lazy-injected"
```

**Diagram sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L33)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L33)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L33)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L33)

### Deep Linking
- The codebase does not implement deep links.
- To support deep linking, register universal links/schemes and handle them at startup to set the initial route accordingly.

[No sources needed since this section provides general guidance]

### Nested Navigation
- The main screen uses a bottom navigation bar with indexed stack to host nested screens for products, posts, and settings.
- Controllers for products, posts, and settings are initialized in the main screen to ensure their bindings are loaded.

```mermaid
sequenceDiagram
participant Main as "MainScreen"
participant Prod as "ProductController"
participant Post as "PostController"
participant Set as "SettingsController"
Main->>Main : "initState()"
Main->>Prod : "Get.find<ProductController>()"
Main->>Post : "Get.find<PostController>()"
Main->>Set : "Get.find<SettingsController>()"
Main->>Main : "Render IndexedStack with Products/Posts/Settings"
```

**Diagram sources**
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L27-L33)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L37-L68)

**Section sources**
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L17-L68)

### Navigation State Management
- The main screen maintains the selected index for bottom navigation.
- Controllers expose observable state for loading, errors, and data lists, enabling reactive UI updates during navigation.

**Section sources**
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L17-L68)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L11-L25)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L11-L25)

### Authentication Integration and Screen Transitions
- Authentication determines the initial route.
- Successful login triggers a replace-all navigation to the main screen.
- The default transition is configured globally.

**Section sources**
- [main.dart](file://lib/main.dart#L19-L27)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L78-L81)
- [main.dart](file://lib/main.dart#L49-L51)

## Dependency Analysis
- Coupling: Routes depend on bindings; bindings depend on controllers; controllers depend on use cases and repositories.
- Cohesion: Each binding encapsulates dependencies for a single route.
- Lazy loading: Dependencies are resolved on demand, reducing startup overhead.
- No circular dependencies observed among bindings and controllers.

```mermaid
graph LR
Routes["app_routes.dart"] --> Pages["app_pages.dart"]
Pages --> AuthBind["auth_binding.dart"]
Pages --> InitBind["initial_binding.dart"]
Pages --> ProdBind["product_binding.dart"]
Pages --> PostBind["post_binding.dart"]
AuthBind --> AuthCtrl["auth_controller.dart"]
InitBind --> ProdCtrl["product_controller.dart"]
InitBind --> PostCtrl["post_controller.dart"]
```

**Diagram sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L42)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L33)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L33)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L115)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)

## Performance Considerations
- Use lazy injection to defer expensive object creation until routes are accessed.
- Prefer replace-all navigation after authentication to avoid unnecessary backstack growth.
- Keep controllers lightweight; move heavy work to use cases and repositories.
- Use observable state to minimize rebuilds and improve UI responsiveness.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Navigation not working:
  - Verify the route name exists in the route constants and is registered in page definitions.
  - Ensure the binding for the target route is declared in the page registration.
- Backstack issues:
  - Confirm whether a replace-all or push navigation is intended for the scenario.
- Authentication loops:
  - Check initial route selection logic and ensure user data is persisted correctly.
- Dependency resolution errors:
  - Ensure all required dependencies are lazy-put in the binding and that constructors accept the injected types.

**Section sources**
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L4-L11)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)

## Conclusion
The application employs a clean separation of concerns for navigation:
- Named routes and page registration provide predictable navigation.
- Bindings integrate dependency injection seamlessly with routing.
- Controllers orchestrate navigation actions and state.
- The main screen demonstrates nested navigation with a bottom bar and indexed stack.
- Authentication influences the initial route and subsequent navigation via replace-all flows.
Future enhancements can include parameterized navigation, deep linking, and route guards for protected routes.