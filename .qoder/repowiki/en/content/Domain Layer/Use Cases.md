# Use Cases

<cite>
**Referenced Files in This Document**
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart)
- [lib/main.dart](file://lib/main.dart)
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
This document explains how use cases are implemented in the Domain Layer, focusing on the LoginUseCase. It covers parameter handling, business logic execution, and result processing. It also documents the use case pattern benefits, input validation, error handling strategies, use case composition, dependency injection via GetX Bindings, integration with repositories and data sources, testing approaches, and performance considerations. The goal is to help developers understand how use cases encapsulate business rules and coordinate domain operations while remaining testable and maintainable.

## Project Structure
The project follows a layered architecture:
- Domain: Entities, repositories, and use cases define the business rules and operations.
- Data: Implements repositories and data sources for remote and local persistence.
- Presentation: Controllers orchestrate UI actions and call use cases.
- DI: GetX Bindings wire dependencies across layers.

```mermaid
graph TB
subgraph "Presentation"
AC["AuthController"]
end
subgraph "Domain"
UC["LoginUseCase"]
AR["AuthRepository (interface)"]
U["User (entity)"]
end
subgraph "Data"
ARI["AuthRepositoryImpl"]
RDS["AuthRemoteDataSource (interface)"]
LDS["AuthLocalDataSource (interface)"]
UR["UserModel"]
end
subgraph "Infrastructure"
EX["AppException"]
FL["Failure"]
end
AC --> UC
UC --> AR
AR --> ARI
ARI --> RDS
ARI --> LDS
ARI --> UR
AC --> FL
ARI --> EX
```

**Diagram sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [lib/main.dart](file://lib/main.dart#L1-L54)
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L1-L38)

## Core Components
- LoginUseCase: Encapsulates the login operation by delegating to the AuthRepository. It accepts username and password and returns Either<Failure, User>.
- AuthRepository (interface): Defines the contract for authentication operations including login, caching, logout, and session checks.
- AuthRepositoryImpl: Implements the repository using AuthRemoteDataSource and AuthLocalDataSource, handling exceptions and mapping to domain entities.
- AuthRemoteDataSource and AuthLocalDataSource: Provide remote and local persistence for authentication.
- AuthController: Orchestrates UI actions, validates inputs, invokes LoginUseCase, and updates UI state.
- Failure and AppException: Standardized error representation and exception hierarchy.

**Section sources**
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

## Architecture Overview
The LoginUseCase sits in the Domain Layer and coordinates with the Data Layer through the AuthRepository interface. The AuthController in the Presentation Layer triggers the use case and handles the result.

```mermaid
sequenceDiagram
participant UI as "Auth UI"
participant AC as "AuthController"
participant UC as "LoginUseCase"
participant AR as "AuthRepository"
participant ARI as "AuthRepositoryImpl"
participant RDS as "AuthRemoteDataSource"
participant LDS as "AuthLocalDataSource"
UI->>AC : "Submit login form"
AC->>AC : "Validate inputs"
AC->>UC : "call(username, password)"
UC->>AR : "login(username, password)"
AR->>ARI : "delegate"
ARI->>RDS : "login(username, password)"
RDS-->>ARI : "UserModel"
ARI->>LDS : "cacheUser(UserModel)"
ARI-->>UC : "Right(User)"
UC-->>AC : "Either<Failure, User>"
AC->>AC : "fold(failure -> set error, user -> navigate)"
```

**Diagram sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L6-L9)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L18-L34)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L21-L45)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L37-L43)

## Detailed Component Analysis

### LoginUseCase
- Purpose: Encapsulate the login business operation and expose a simple interface to the presentation layer.
- Parameter handling: Accepts username and password as required named parameters.
- Business logic execution: Delegates to AuthRepository.login, which orchestrates remote authentication and local caching.
- Result processing: Returns Either<Failure, User>, allowing the caller to handle success or failure uniformly.

```mermaid
classDiagram
class LoginUseCase {
-AuthRepository _repository
+call(username, password) Future~Either~Failure, User~~
}
class AuthRepository {
<<abstract>>
+login(username, password) Future~Either~Failure, User~~
+getCachedUser() Future~Either~Failure, User~~
+cacheUser(user) Future~Either~Failure, void~~
+logout() Future~Either~Failure, void~~
+isLoggedIn() Future~Either~Failure, bool~~
}
LoginUseCase --> AuthRepository : "delegates"
```

**Diagram sources**
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)

**Section sources**
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

### AuthRepository and AuthRepositoryImpl
- AuthRepository defines the contract for authentication operations.
- AuthRepositoryImpl implements the contract:
  - Remote login via AuthRemoteDataSource.
  - Local caching via AuthLocalDataSource.
  - Exception mapping to standardized Failure types.
  - Entity mapping from UserModel to User.

```mermaid
classDiagram
class AuthRepository {
<<abstract>>
+login(username, password) Future~Either~Failure, User~~
+getCachedUser() Future~Either~Failure, User~~
+cacheUser(user) Future~Either~Failure, void~~
+logout() Future~Either~Failure, void~~
+isLoggedIn() Future~Either~Failure, bool~~
}
class AuthRepositoryImpl {
-AuthRemoteDataSource _remoteDataSource
-AuthLocalDataSource _localDataSource
+login(username, password) Future~Either~Failure, User~~
+getCachedUser() Future~Either~Failure, User~~
+cacheUser(user) Future~Either~Failure, void~~
+logout() Future~Either~Failure, void~~
+isLoggedIn() Future~Either~Failure, bool~~
}
class AuthRemoteDataSource {
<<abstract>>
+login(username, password) Future~UserModel~~
}
class AuthLocalDataSource {
<<abstract>>
+getCachedUser() Future~UserModel~~
+cacheUser(user) Future~void~~
+clearCachedUser() Future~void~~
+isLoggedIn() Future~bool~~
}
class UserModel {
+int id
+string username
+string email
+string firstName
+string lastName
+string gender
+string image
+string token
+string refreshToken
}
class User {
+int id
+string username
+string email
+string firstName
+string lastName
+string gender
+string image
+string token
+string refreshToken
}
AuthRepository <|.. AuthRepositoryImpl
AuthRepositoryImpl --> AuthRemoteDataSource : "uses"
AuthRepositoryImpl --> AuthLocalDataSource : "uses"
UserModel --|> User : "extends"
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L3-L14)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Data Sources and Entities
- AuthRemoteDataSourceImpl performs network login, checks connectivity, and maps responses to UserModel or throws appropriate exceptions.
- AuthLocalDataSourceImpl manages cached user data and tokens using GetStorage.
- UserModel extends User and provides JSON serialization and conversion from User.

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Presentation Layer Integration
- AuthController orchestrates the login flow:
  - Validates form inputs.
  - Calls LoginUseCase with trimmed username and password.
  - Handles Either result via fold to update UI state and navigate on success.
  - Provides helpers for password visibility and form validation.

```mermaid
flowchart TD
Start(["User submits login"]) --> Validate["Validate form inputs"]
Validate --> Valid{"Valid?"}
Valid --> |No| ShowError["Set error message and stop"]
Valid --> |Yes| CallUseCase["Call LoginUseCase(username, password)"]
CallUseCase --> Result{"Either.Left or Either.Right?"}
Result --> |Left| SetError["Set failure message and stop loading"]
Result --> |Right| Navigate["Set user, mark logged in, navigate to main screen"]
ShowError --> End(["End"])
SetError --> End
Navigate --> End
```

**Diagram sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)

**Section sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

### Dependency Injection and Composition
- AuthBinding wires dependencies using Get.lazyPut:
  - Core services: DioClient, Dio, GetStorage, Connectivity, NetworkInfo.
  - Data layer: AuthRemoteDataSource, AuthLocalDataSource, AuthRepositoryImpl.
  - Domain layer: LoginUseCase.
  - Presentation: AuthController.
- This enables use case composition at runtime and supports easy mocking in tests.

**Section sources**
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)

## Dependency Analysis
- Cohesion: LoginUseCase is cohesive around a single responsibility—delegating login to the repository.
- Coupling: Low coupling through the AuthRepository interface; implementations can be swapped.
- External dependencies: Dartz for Either, GetX for DI and reactive state, Dio for networking, GetStorage for caching.
- Circular dependencies: None observed; the flow is unidirectional from presentation to domain to data.

```mermaid
graph LR
AC["AuthController"] --> UC["LoginUseCase"]
UC --> AR["AuthRepository (interface)"]
AR --> ARI["AuthRepositoryImpl"]
ARI --> RDS["AuthRemoteDataSourceImpl"]
ARI --> LDS["AuthLocalDataSourceImpl"]
ARI --> UM["UserModel"]
UM --> U["User (entity)"]
AC --> FL["Failure"]
ARI --> EX["AppException"]
```

**Diagram sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

**Section sources**
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L1-L38)

## Performance Considerations
- Network calls: AuthRemoteDataSourceImpl checks connectivity before requests and uses a fixed header; ensure timeouts and retry policies are configured at the Dio level.
- Caching: AuthLocalDataSourceImpl caches user and token; consider lazy loading and avoiding large payloads in storage.
- Reactive updates: AuthController uses reactive variables; keep UI updates minimal and avoid unnecessary rebuilds.
- Error mapping: Exceptions are mapped to Failure early; minimize repeated conversions and keep entity mapping efficient.
- Memory: User and UserModel are lightweight; avoid retaining large lists until necessary.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and strategies:
- Authentication failures:
  - Verify network connectivity before login.
  - Inspect Failure messages returned by LoginUseCase and display user-friendly messages.
- Exception mapping:
  - AppException subclasses are mapped to Failure subclasses; ensure consistent error codes and messages.
- State handling:
  - AuthController sets loading flags and error messages; confirm UI reflects Either.left vs Either.right outcomes.
- Token and cache:
  - Ensure tokens are stored and retrieved correctly; clear cache on logout.

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L22-L33)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L25-L64)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L37-L55)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

## Conclusion
LoginUseCase demonstrates a clean separation of concerns by encapsulating the login business rule and delegating infrastructure concerns to the repository and data sources. The use case pattern improves testability, maintainability, and composability. With GetX Bindings, dependency injection is straightforward and supports easy mocking. Standardized error handling via Failure and AppException ensures consistent error reporting across layers. Following the outlined practices helps preserve these benefits while scaling to more complex use cases.