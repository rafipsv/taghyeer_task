# Dependency Injection Bindings

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_pages.dart](file://lib/app/routes/app_pages.dart)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart)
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
This document explains the GetX dependency injection system used in the project. It focuses on the binding pattern, lazy loading versus eager loading strategies, singleton management, and how controllers are bound to views. It also documents the lifecycle of bindings, scope management, and memory optimization techniques. Practical examples of binding implementations, dependency resolution patterns, and integration with the GetX navigation system are included, along with common patterns, performance considerations, and troubleshooting tips.

## Project Structure
The dependency injection is organized around route-scoped Bindings. Each screen or group of related screens defines a Binding class that declares and wires dependencies via Get.lazyPut. The routing layer attaches a Binding to each route so dependencies are initialized when the route is navigated to.

```mermaid
graph TB
subgraph "App Initialization"
M["main.dart<br/>Initialize storage, theme, run app"]
end
subgraph "Routing Layer"
AP["app_pages.dart<br/>Define routes and attach Bindings"]
end
subgraph "Bindings"
AB["AuthBinding"]
IB["InitialBinding"]
PB["PostBinding"]
PrB["ProductBinding"]
end
subgraph "Controllers"
AC["AuthController"]
PC["PostController"]
PrC["ProductController"]
TC["ThemeController"]
end
M --> AP
AP --> AB
AP --> IB
AP --> PB
AP --> PrB
AB --> AC
IB --> AC
IB --> PC
IB --> PrC
IB --> TC
PB --> PC
PrB --> PrC
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L32)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L32)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)

## Core Components
- Bindings: Route-scoped dependency containers that declare and wire dependencies using Get.lazyPut. They ensure dependencies are created lazily and reused per scope.
- Controllers: Business logic and state holders extending GetxController. They receive dependencies through constructor injection.
- Navigation: GetPage entries in app_pages.dart associate a Binding with each route.
- Singleton management: Getx’s default behavior is to reuse instances created via Get.lazyPut within the same scope. Global singletons can be registered via Get.put during app initialization.

Key implementation references:
- Route-to-binding mapping and lazyPut wiring: [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41), [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36), [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80), [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L32), [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L32)
- Constructor-injected controllers: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9), [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9), [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- Global singleton registration: [main.dart](file://lib/main.dart#L17-L17), [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L12-L32)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L12-L32)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- [main.dart](file://lib/main.dart#L17-L17)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

## Architecture Overview
The system follows a layered dependency graph:
- Core dependencies (Dio, GetStorage, Connectivity, NetworkInfo) are created lazily and shared across modules.
- Domain and data layers depend on core services.
- Use cases orchestrate domain logic and depend on repositories.
- Repositories depend on remote/local datasources.
- Controllers depend on use cases and are injected via Bindings.

```mermaid
graph LR
subgraph "Core"
DC["DioClient"]
D["Dio"]
GS["GetStorage"]
C["Connectivity"]
NI["NetworkInfo"]
end
subgraph "Domain/Data"
ALS["AuthLocalDataSource"]
ARS["AuthRemoteDataSource"]
AR["AuthRepository"]
PU["LoginUseCase"]
PRS["PostRemoteDataSource"]
PR["PostRepository"]
PUC["GetPostsUseCase"]
PRDS["ProductRemoteDataSource"]
PRR["ProductRepository"]
PrUC["GetProductsUseCase"]
end
subgraph "Controllers"
AC["AuthController"]
PC["PostController"]
PrC["ProductController"]
end
DC --> D
D --> ARS
D --> PRS
D --> PRDS
GS --> ALS
C --> NI
NI --> ARS
NI --> PRS
NI --> PRDS
ALS --> AR
ARS --> AR
AR --> PU
PRS --> PR
PRDS --> PRR
PR --> PUC
PRR --> PrUC
PU --> AC
PUC --> PC
PrUC --> PrC
```

**Diagram sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L16-L31)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L16-L31)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)

## Detailed Component Analysis

### Binding Pattern and Lazy Loading vs Eager Loading
- Lazy loading: Dependencies are created on first access using Get.lazyPut. This defers instantiation until needed, reducing startup overhead and memory footprint.
- Eager loading: Not used in the current codebase; dependencies are not pre-instantiated at app startup.
- Singleton behavior: Within a given scope (route), Get.lazyPut returns the same instance. Global singletons can be registered via Get.put.

Evidence:
- Lazy creation of core services and domain objects: [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35), [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50), [post_binding.dart](file://lib/app/bindings/post_binding.dart#L16-L31), [product_binding.dart](file://lib/app/bindings/product_binding.dart#L16-L31)
- Constructor injection of use cases into controllers: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9), [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9), [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)

**Section sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L16-L31)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L16-L31)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)

### AuthBinding Implementation
AuthBinding wires authentication-related dependencies:
- Core services: DioClient, Dio, GetStorage, Connectivity, NetworkInfo
- Data sources: AuthLocalDataSource, AuthRemoteDataSource
- Repository and use case: AuthRepository, LoginUseCase
- Controller: AuthController

```mermaid
classDiagram
class AuthBinding {
+dependencies()
}
class AuthController {
+login()
+checkAuthStatus()
+clearUser()
}
class LoginUseCase
class AuthRepository
class AuthRemoteDataSource
class AuthLocalDataSource
class DioClient
class Dio
class GetStorage
class Connectivity
class NetworkInfo
AuthBinding --> AuthController : "binds"
AuthController --> LoginUseCase : "receives via constructor"
LoginUseCase --> AuthRepository : "calls"
AuthRepository --> AuthRemoteDataSource : "uses"
AuthRepository --> AuthLocalDataSource : "uses"
AuthBinding --> DioClient : "lazyPut"
AuthBinding --> Dio : "lazyPut"
AuthBinding --> GetStorage : "lazyPut"
AuthBinding --> Connectivity : "lazyPut"
AuthBinding --> NetworkInfo : "lazyPut"
```

**Diagram sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)

**Section sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)

### InitialBinding Implementation
InitialBinding wires core, theme, and shared domain dependencies:
- Core services: DioClient, Dio, GetStorage, Connectivity, NetworkInfo
- ThemeController: global singleton registered via Get.put during app initialization
- Auth: AuthLocalDataSource, AuthRemoteDataSource, AuthRepository, LoginUseCase, AuthController
- Products: ProductRemoteDataSource, ProductRepository, GetProductsUseCase, ProductController
- Posts: PostRemoteDataSource, PostRepository, GetPostsUseCase, PostController
- Settings: SettingsController (constructor injection shown in binding)

```mermaid
sequenceDiagram
participant App as "App Startup"
participant Main as "main.dart"
participant Theme as "ThemeController"
participant Router as "GetMaterialApp"
participant Pages as "AppPages"
participant IB as "InitialBinding"
participant AC as "AuthController"
participant PC as "PostController"
participant PrC as "ProductController"
App->>Main : "main()"
Main->>Main : "GetStorage.init()"
Main->>Theme : "Get.put(ThemeController())"
Main->>Router : "runApp(...)"
Router->>Pages : "getPages"
Pages-->>Router : "List of GetPage with bindings"
Router->>IB : "dependencies()"
IB-->>AC : "AuthController injected"
IB-->>PC : "PostController injected"
IB-->>PrC : "ProductController injected"
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)

**Section sources**
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [main.dart](file://lib/main.dart#L10-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)

### Binding Lifecycle and Scope Management
- Lifecycle: Bindings.dependencies() is invoked when the associated route is navigated to. Controllers receive dependencies via constructor injection and manage their own lifecycle via GetxController methods (onInit, onClose).
- Scope: Each GetPage has its own Binding scope. Dependencies created via Get.lazyPut are scoped to that route and reused during the route lifetime. Global singletons (registered via Get.put) persist across scopes.

References:
- Route binding attachment: [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- Controller lifecycle: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L38-L49), [post_controller.dart](file://lib/app/controllers/post_controller.dart#L26-L30), [product_controller.dart](file://lib/app/controllers/product_controller.dart#L26-L30)
- Global singleton registration: [main.dart](file://lib/main.dart#L17-L17)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L38-L49)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L26-L30)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L26-L30)
- [main.dart](file://lib/main.dart#L17-L17)

### Memory Optimization Techniques
- Lazy instantiation: Use Get.lazyPut to defer object creation until accessed, minimizing startup cost.
- Reuse within scope: Get.lazyPut returns the same instance per scope, avoiding redundant allocations.
- Dispose controllers: Implement onClose in controllers to release resources (e.g., TextEditingController).
- Avoid retaining unnecessary references: Keep bindings minimal and focused to the route’s needs.

References:
- LazyPut usage: [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35), [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50), [post_binding.dart](file://lib/app/bindings/post_binding.dart#L16-L31), [product_binding.dart](file://lib/app/bindings/product_binding.dart#L16-L31)
- Controller disposal: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L45-L49)

**Section sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart#L16-L31)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart#L16-L31)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L45-L49)

### Integration with GetX Navigation System
- Routes define bindings via GetPage(binding: ...).
- On navigation to a route, the Binding.dependencies() method runs and injects dependencies into controllers.
- Example: Login route binds AuthBinding; Main route binds InitialBinding.

References:
- Route definitions and bindings: [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- Navigation usage in controller: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L78-L78)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L78-L78)

### Common Binding Patterns and Examples
- Core-first pattern: Register core services (DioClient, Dio, GetStorage, Connectivity, NetworkInfo) early in each Binding.
- Domain aggregation: Group domain objects (datasources, repository, use case) under a single Binding.
- Controller injection: Pass use cases into controllers via constructors for testability and clarity.
- Global singletons: Use Get.put for cross-cutting concerns (e.g., ThemeController).

References:
- Core registration: [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L22), [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L34)
- Domain wiring: [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L25-L35), [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L40-L50)
- Controller injection: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9), [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9), [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- Global singleton: [main.dart](file://lib/main.dart#L17-L17), [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

**Section sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- [main.dart](file://lib/main.dart#L17-L17)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

## Dependency Analysis
This section maps the dependency relationships among bindings, controllers, and their collaborators.

```mermaid
graph TB
subgraph "Auth Route"
AB["AuthBinding"]
AC["AuthController"]
end
subgraph "Main Route"
IB["InitialBinding"]
AC2["AuthController"]
PC["PostController"]
PrC["ProductController"]
TC["ThemeController"]
end
AB --> AC
IB --> AC2
IB --> PC
IB --> PrC
IB --> TC
```

**Diagram sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

**Section sources**
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L9)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L9)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L11)

## Performance Considerations
- Prefer Get.lazyPut for most dependencies to avoid unnecessary allocations at startup.
- Minimize cross-route dependencies to reduce memory retention across screens.
- Use Get.put sparingly for truly global services to prevent tight coupling.
- Dispose controllers and resources in onClose to prevent leaks.
- Keep bindings small and focused to the route’s needs.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Missing dependency error: Ensure all dependencies used by a controller are registered in the corresponding Binding.dependencies().
- Incorrect singleton scope: If a service must be global, register it via Get.put during app initialization; otherwise rely on route-scoped lazyPut.
- Resource leaks: Implement onClose in controllers to dispose of controllers and streams.
- Navigation issues: Verify that the correct Binding is attached to the target route in app_pages.dart.

References:
- Binding registration: [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35), [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50)
- Controller lifecycle: [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L45-L49)
- Route binding: [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- Global singleton registration: [main.dart](file://lib/main.dart#L17-L17)

**Section sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L18-L35)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L30-L50)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L45-L49)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [main.dart](file://lib/main.dart#L17-L17)

## Conclusion
The project employs a clean, route-scoped dependency injection model powered by GetX. Bindings encapsulate dependency setup, leveraging lazy loading and singleton semantics per scope. Controllers receive dependencies via constructor injection, enabling testability and clear ownership. The navigation system integrates tightly with Bindings, ensuring dependencies are provisioned precisely when needed. Following the patterns demonstrated here—core-first wiring, domain aggregation, and disciplined lifecycle management—supports maintainability, performance, and scalability.