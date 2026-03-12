# Application Architecture

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [instruction.md](file://instruction.md)
- [app_routes.dart](file://lib/app/routes/app_routes.dart)
- [app_pages.dart](file://lib/app/routes/app_pages.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [settings_controller.dart](file://lib/app/controllers/settings_controller.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [products_screen.dart](file://lib/presentation/screens/products/products_screen.dart)
- [posts_screen.dart](file://lib/presentation/screens/posts/posts_screen.dart)
- [settings_screen.dart](file://lib/presentation/screens/settings/settings_screen.dart)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [user_model.dart](file://lib/data/models/user_model.dart)
- [product_model.dart](file://lib/data/models/product_model.dart)
- [post_model.dart](file://lib/data/models/post_model.dart)
- [user.dart](file://lib/domain/entities/user.dart)
- [product.dart](file://lib/domain/entities/product.dart)
- [post.dart](file://lib/domain/entities/post.dart)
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
10. [Appendices](#appendices)

## Introduction
This document describes the architectural design of the Taghyeer Task application, which implements Clean Architecture with four layers: Presentation, Domain, Data, and Core. The system emphasizes separation of concerns, dependency inversion, testability, and maintainability. It leverages GetX for reactive state management, routing, and dependency injection. The architecture cleanly separates UI concerns (Presentation) from business logic (Domain), data access (Data), and cross-cutting infrastructure (Core). Design patterns include Repository, Dependency Injection via GetX Bindings, and Reactive Programming with GetX controllers and observables.

## Project Structure
The application follows a feature-centric layout under lib/, organized into four primary architectural layers plus presentation and app-level orchestration:
- Core: constants, network clients, errors, and utilities
- Domain: entities, use cases, and repository interfaces
- Data: models, data sources, and repository implementations
- Presentation: screens and controllers (GetX-based state management)
- App: routing, navigation bindings, and theme management

```mermaid
graph TB
subgraph "Presentation"
PS["presentation/screens/*"]
PC["app/controllers/*"]
end
subgraph "Domain"
ENT["domain/entities/*"]
USEC["domain/usecases/*"]
DREPO["domain/repositories/*"]
end
subgraph "Data"
MODELS["data/models/*"]
DSRC["data/datasources/*"]
DREPOIMPL["data/repositories/*_impl.dart"]
end
subgraph "Core"
CONST["core/constants/*"]
NET["core/network/*"]
ERR["core/errors/*"]
UTIL["core/utils/*"]
end
APP["app/*"]
MAIN["lib/main.dart"]
MAIN --> APP
APP --> PS
PS --> PC
PC --> DREPO
DREPO --> DREPOIMPL
DREPOIMPL --> DSRC
DSRC --> MODELS
DREPOIMPL --> ENT
DREPO --> USEC
USEC --> ENT
APP --> CONST
APP --> NET
APP --> ERR
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L1-L54)
- [instruction.md](file://instruction.md#L140-L215)

**Section sources**
- [instruction.md](file://instruction.md#L140-L215)

## Core Components
- Entry point and bootstrapping: Initializes GetStorage, sets up ThemeController, determines initial route based on persisted user data, and runs the app with GetMaterialApp.
- Routing and navigation: Centralized routes and pages define named routes and associated screens with optional bindings.
- Dependency Injection: InitialBinding wires core services (Dio, GetStorage, Connectivity, NetworkInfo), domain repositories, use cases, and controllers lazily.
- Theme management: Reactive ThemeController persists and toggles theme mode using GetStorage and Get.changeThemeMode.
- Core infrastructure: App constants, Dio client with interceptors, and error abstractions unify configuration and error handling.

**Section sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L13-L42)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L49)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L52)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L86)

## Architecture Overview
The system adheres to Clean Architecture principles:
- Presentation depends on Domain abstractions (use cases and repository interfaces).
- Domain depends only on Entities and abstractions (interfaces).
- Data implements Domain interfaces using Models and DataSources.
- Core provides reusable infrastructure services consumed by Data and Presentation.

```mermaid
graph LR
P["Presentation<br/>Controllers, Screens"] --> U["Domain<br/>UseCases"]
U --> RIF["Domain Repositories (Interfaces)"]
RIF --> RIMP["Data Repositories (Implementations)"]
RIMP --> DS["Data Sources<br/>Remote/Local"]
DS --> M["Models"]
RIMP --> E["Entities"]
P --> C["Core<br/>Constants, Network, Errors"]
C --> DS
C --> P
```

**Diagram sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [user_model.dart](file://lib/data/models/user_model.dart)
- [product_model.dart](file://lib/data/models/product_model.dart)
- [post_model.dart](file://lib/data/models/post_model.dart)
- [user.dart](file://lib/domain/entities/user.dart)
- [product.dart](file://lib/domain/entities/product.dart)
- [post.dart](file://lib/domain/entities/post.dart)

## Detailed Component Analysis

### Presentation Layer
- Controllers: AuthController, ProductController, PostController, SettingsController manage reactive state and coordinate with Domain use cases and Data repositories.
- Screens: LoginScreen, MainScreen, ProductsScreen, PostsScreen, SettingsScreen render UI and bind to controller state.
- Routing and Bindings: AppPages defines named routes and pages; bindings initialize controllers and their dependencies.

```mermaid
sequenceDiagram
participant User as "User"
participant LoginScreen as "LoginScreen"
participant AuthController as "AuthController"
participant LoginUseCase as "LoginUseCase"
participant AuthRepo as "AuthRepository"
participant AuthLocalDS as "AuthLocalDataSource"
participant AuthRemoteDS as "AuthRemoteDataSource"
User->>LoginScreen : "Tap Login"
LoginScreen->>AuthController : "onLogin(username, password)"
AuthController->>LoginUseCase : "call(credentials)"
LoginUseCase->>AuthRepo : "login(credentials)"
AuthRepo->>AuthRemoteDS : "login(credentials)"
AuthRemoteDS-->>AuthRepo : "UserModel"
AuthRepo->>AuthLocalDS : "saveUser(UserModel)"
AuthLocalDS-->>AuthRepo : "success"
AuthRepo-->>LoginUseCase : "User"
LoginUseCase-->>AuthController : "User"
AuthController-->>LoginScreen : "navigateToMain()"
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L21)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)

### Domain Layer
- Entities: Immutable data carriers (User, Product, Post) define the core business data structures.
- Use Cases: Encapsulate application-specific business rules (LoginUseCase, GetProductsUseCase, GetPostsUseCase).
- Repository Interfaces: Define contracts for data access (AuthRepository, ProductRepository, PostRepository).

```mermaid
classDiagram
class User {
<<entity>>
}
class Product {
<<entity>>
}
class Post {
<<entity>>
}
class LoginUseCase {
+call(credentials) User
}
class GetProductsUseCase {
+call(params) Product[]
}
class GetPostsUseCase {
+call(params) Post[]
}
class AuthRepository {
<<interface>>
+login(credentials) User
}
class ProductRepository {
<<interface>>
+getProducts(params) Product[]
}
class PostRepository {
<<interface>>
+getPosts(params) Post[]
}
LoginUseCase --> AuthRepository : "uses"
GetProductsUseCase --> ProductRepository : "uses"
GetPostsUseCase --> PostRepository : "uses"
AuthRepository --> User : "returns"
ProductRepository --> Product : "returns"
PostRepository --> Post : "returns"
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart)
- [product.dart](file://lib/domain/entities/product.dart)
- [post.dart](file://lib/domain/entities/post.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart)

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart)
- [product.dart](file://lib/domain/entities/product.dart)
- [post.dart](file://lib/domain/entities/post.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart)

### Data Layer
- Models: Serializable DTOs (UserModel, ProductModel, PostModel) used by DataSources.
- Data Sources: Remote and Local implementations for each feature (AuthRemoteDataSource, AuthLocalDataSource, ProductRemoteDataSource, PostRemoteDataSource).
- Repository Implementations: Implement Domain repository interfaces using DataSources and Models.

```mermaid
classDiagram
class UserModel {
<<model>>
}
class ProductModel {
<<model>>
}
class PostModel {
<<model>>
}
class AuthRemoteDataSource {
<<interface>>
+login(credentials) UserModel
}
class AuthLocalDataSource {
<<interface>>
+saveUser(UserModel) void
+getUser() UserModel?
}
class ProductRemoteDataSource {
<<interface>>
+getProducts(params) ProductModel[]
}
class PostRemoteDataSource {
<<interface>>
+getPosts(params) PostModel[]
}
class AuthRepositoryImpl {
-remote : AuthRemoteDataSource
-local : AuthLocalDataSource
+login(credentials) UserModel
}
class ProductRepositoryImpl {
-remote : ProductRemoteDataSource
}
class PostRepositoryImpl {
-remote : PostRemoteDataSource
}
AuthRepositoryImpl --> AuthRemoteDataSource : "uses"
AuthRepositoryImpl --> AuthLocalDataSource : "uses"
ProductRepositoryImpl --> ProductRemoteDataSource : "uses"
PostRepositoryImpl --> PostRemoteDataSource : "uses"
AuthRemoteDataSource --> UserModel : "returns"
ProductRemoteDataSource --> ProductModel : "returns"
PostRemoteDataSource --> PostModel : "returns"
```

**Diagram sources**
- [user_model.dart](file://lib/data/models/user_model.dart)
- [product_model.dart](file://lib/data/models/product_model.dart)
- [post_model.dart](file://lib/data/models/post_model.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)

**Section sources**
- [user_model.dart](file://lib/data/models/user_model.dart)
- [product_model.dart](file://lib/data/models/product_model.dart)
- [post_model.dart](file://lib/data/models/post_model.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)

### Core Layer
- Constants: App-wide constants for keys, timeouts, defaults, and demo credentials.
- Network: DioClient encapsulates HTTP configuration, interceptors, and CRUD helpers.
- Errors: Typed exceptions and failures for robust error modeling across layers.

```mermaid
flowchart TD
Start(["Network Request"]) --> Build["Build DioClient with BaseOptions"]
Build --> AddInterceptors["Add Interceptors<br/>Auth Token, Logging"]
AddInterceptors --> Send["Send HTTP Request"]
Send --> Resp{"Response OK?"}
Resp --> |Yes| Parse["Parse Response"]
Resp --> |No| MapErr["Map DioException to Failure/Exception"]
Parse --> Done(["Return Data"])
MapErr --> Done
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L8-L50)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L86)

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L52)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L86)

## Dependency Analysis
- Dependency Inversion: Presentation depends on Domain abstractions; Data implements Domain interfaces. This decouples UI from data access logic.
- Dependency Injection: GetX Bindings register lazy singletons for core services, repositories, use cases, and controllers. This centralizes instantiation and enables easy mocking in tests.
- Coupling and Cohesion: Each feature module (Auth, Products, Posts) maintains cohesive components around a single responsibility and interacts through interfaces.

```mermaid
graph TB
subgraph "Bindings"
IB["InitialBinding"]
AB["AuthBinding"]
PB["ProductBinding"]
PostB["PostBinding"]
end
IB --> NET["DioClient"]
IB --> ST["GetStorage"]
IB --> CONN["Connectivity"]
IB --> NINF["NetworkInfo"]
IB --> AUTHC["AuthController"]
IB --> PRODC["ProductController"]
IB --> POSTC["PostController"]
IB --> SECC["SettingsController"]
AUTHC --> AUI["LoginUseCase"]
PRODC --> GPCU["GetProductsUseCase"]
POSTC --> GPSU["GetPostsUseCase"]
AUI --> AR["AuthRepository"]
GPCU --> PR["ProductRepository"]
GPSU --> POR["PostRepository"]
```

**Diagram sources**
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)

**Section sources**
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L80)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [product_binding.dart](file://lib/app/bindings/product_binding.dart)
- [post_binding.dart](file://lib/app/bindings/post_binding.dart)

## Performance Considerations
- Lazy initialization: Get.lazyPut defers creation until first use, reducing startup overhead.
- Reactive updates: GetX controllers update UI efficiently when observable state changes.
- Network configuration: Shared Dio client with interceptors minimizes duplication and improves request consistency.
- Pagination defaults: Centralized constants for limit and skip support scalable data loading.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Error modeling: Use typed exceptions and failures to differentiate server, network, cache, unauthorized, not-found, timeout, and validation scenarios.
- Logging: Dio interceptors log requests/responses in debug builds to aid diagnostics.
- Theme persistence: ThemeController reads and writes theme mode to GetStorage to persist user preference.
- Route resolution: AppPages centralizes route registration and bindings to avoid runtime navigation issues.

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L28)
- [app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)

## Conclusion
The Taghyeer Task application demonstrates a clean, layered architecture that enforces separation of concerns and dependency inversion. GetX powers routing, DI, and reactive state management, enabling testable and maintainable code. The Repository pattern abstracts data access, while Core services provide shared infrastructure. This design supports scalability, clear feature boundaries, and robust error handling across the application.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Layer Responsibilities and Interactions
- Presentation: Renders UI, manages reactive state, and orchestrates user actions via controllers.
- Domain: Encapsulates business rules and use cases; exposes repository interfaces to Data.
- Data: Implements repository interfaces using models and data sources; handles remote/local data.
- Core: Provides constants, network client, and error abstractions reused across layers.

[No sources needed since this section provides general guidance]