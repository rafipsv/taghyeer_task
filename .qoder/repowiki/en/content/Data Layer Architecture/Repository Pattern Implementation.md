# Repository Pattern Implementation

<cite>
**Referenced Files in This Document**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [main.dart](file://lib/main.dart)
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
This document explains the Repository Pattern implementation in the data layer, focusing on how AuthRepositoryImpl coordinates between remote and local data sources while enforcing a unified error-handling strategy using the Either type from the Dartz library. It also documents the dependency injection approach via GetX bindings, and demonstrates how repository methods implement login, logout, user caching, and authentication status checks. The benefits of this pattern for testability, maintainability, and separation of concerns are highlighted throughout.

## Project Structure
The authentication data layer follows a layered architecture:
- Domain defines the repository interface that abstracts business logic from data sources.
- Data implements the repository and composes two data sources: remote (HTTP) and local (persistent storage).
- Core provides shared error models, exceptions, and utilities for converting errors to domain failures.
- App bindings configure dependency injection using GetX lazy loading.

```mermaid
graph TB
subgraph "Domain Layer"
DR["AuthRepository (interface)"]
end
subgraph "Data Layer"
RI["AuthRepositoryImpl"]
RDS["AuthRemoteDataSource (interface)"]
LDS["AuthLocalDataSource (interface)"]
RDSImpl["AuthRemoteDataSourceImpl"]
LDSImpl["AuthLocalDataSourceImpl"]
end
subgraph "Core Layer"
EX["AppException hierarchy"]
FL["Failure hierarchy"]
AU["AppUtils"]
end
subgraph "App Layer"
AB["AuthBinding"]
IB["InitialBinding"]
AC["AuthController"]
end
DR --> RI
RI --> RDS
RI --> LDS
RDSImpl --> RDS
LDSImpl --> LDS
AU --> EX
AU --> FL
AB --> RI
IB --> RI
AC --> DR
```

**Diagram sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L99)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)

**Section sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L1-L38)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L1-L82)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [main.dart](file://lib/main.dart#L1-L54)

## Core Components
- AuthRepository (domain): Defines the contract for authentication operations returning Either<Failure, T>.
- AuthRepositoryImpl (data): Implements the contract, orchestrating remote and local data sources.
- AuthRemoteDataSource/AuthRemoteDataSourceImpl: Handles HTTP login via Dio and network checks.
- AuthLocalDataSource/AuthLocalDataSourceImpl: Manages persistent caching and retrieval of user and tokens.
- AppException/Failure: Shared error models and conversion utilities.
- AppUtils: Converts platform/network exceptions to domain failures.
- GetX Bindings: Provide constructor-injected instances of repository and data sources.
- AuthController: Uses the repository via use cases to drive UI state.

**Section sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L99)
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)

## Architecture Overview
The repository acts as a central coordinator:
- Remote-first login: Calls remote data source, then caches the result locally.
- Local fallback: Provides cached user and authentication status from local storage.
- Unified error handling: Wraps exceptions into domain failures using AppUtils.
- DI-driven composition: Injects remote and local data sources into the repository.

```mermaid
sequenceDiagram
participant UI as "AuthController"
participant UC as "LoginUseCase"
participant Repo as "AuthRepositoryImpl"
participant RDS as "AuthRemoteDataSourceImpl"
participant LDS as "AuthLocalDataSourceImpl"
UI->>UC : "invoke with credentials"
UC->>Repo : "login(username, password)"
Repo->>RDS : "login()"
RDS-->>Repo : "UserModel"
Repo->>LDS : "cacheUser(UserModel)"
LDS-->>Repo : "void"
Repo-->>UC : "Either<Failure, User>"
UC-->>UI : "Either<Failure, User>"
UI->>UI : "fold to update state"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)

## Detailed Component Analysis

### AuthRepositoryImpl: Central Coordinator
Responsibilities:
- Implements all repository methods with Either-based return types.
- Coordinates remote and local data sources per operation.
- Converts exceptions to domain failures using AppUtils.
- Returns typed results for downstream consumers.

Key methods and behaviors:
- login: Calls remote login, caches the returned user model, and returns either a user or a failure.
- getCachedUser: Retrieves a cached user from local storage.
- cacheUser: Persists a user entity to local storage after converting to model.
- logout: Clears cached user and token from local storage.
- isLoggedIn: Checks presence of cached user to determine authentication status.

Error handling strategy:
- Try/catch around each operation.
- Catches AppException and converts to Failure via AppUtils.exceptionToFailure.
- Catches generic exceptions and wraps them in UnknownFailure.
- Returns Left(Failure) or Right(result) consistently.

Method signatures (paths):
- [login](file://lib/data/repositories/auth_repository_impl.dart#L18-L34)
- [getCachedUser](file://lib/data/repositories/auth_repository_impl.dart#L36-L46)
- [cacheUser](file://lib/data/repositories/auth_repository_impl.dart#L48-L58)
- [logout](file://lib/data/repositories/auth_repository_impl.dart#L60-L70)
- [isLoggedIn](file://lib/data/repositories/auth_repository_impl.dart#L72-L82)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### AuthRemoteDataSourceImpl: Network Operations
Responsibilities:
- Performs HTTP login using Dio.
- Validates network connectivity via NetworkInfo.
- Translates Dio exceptions into AppException variants.
- Parses successful responses into UserModel.

Key behaviors:
- Network check before request.
- Robust error mapping for timeouts, connection errors, bad responses, and unexpected errors.
- Returns UserModel on success; throws appropriate AppException on failure.

Method signature (path):
- [login](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)

### AuthLocalDataSourceImpl: Persistent Storage
Responsibilities:
- Reads/writes cached user and token to persistent storage.
- Determines authentication status based on presence of cached user.
- Provides token retrieval for authorized requests.

Key behaviors:
- Encodes/decodes JSON for persistence.
- Throws CacheException when no cached user is present.
- Returns boolean for isLoggedIn based on stored user key.

Method signatures (paths):
- [getCachedUser](file://lib/data/datasources/auth_local_datasource.dart#L25-L34)
- [cacheUser](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)
- [clearCachedUser](file://lib/data/datasources/auth_local_datasource.dart#L45-L49)
- [isLoggedIn](file://lib/data/datasources/auth_local_datasource.dart#L51-L55)
- [getToken](file://lib/data/datasources/auth_local_datasource.dart#L57-L60)

**Section sources**
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)

### Error Handling Strategy with Dartz
Pattern:
- Every repository method returns Future<Either<Failure, T>>.
- Exceptions are caught and mapped to Failure subclasses using AppUtils.exceptionToFailure.
- Unknown errors are wrapped in UnknownFailure.
- Consumers fold the Either to handle Left(failure) or Right(success).

Mapping overview:
- NetworkException -> NetworkFailure
- ServerException -> ServerFailure (with optional code)
- UnauthorizedException -> UnauthorizedFailure
- NotFoundException -> NotFoundFailure
- TimeoutException -> TimeoutFailure
- CacheException -> CacheFailure
- ValidationException -> ValidationFailure
- Other AppException -> UnknownFailure

Example paths:
- [Either-returning methods](file://lib/data/repositories/auth_repository_impl.dart#L17-L82)
- [AppUtils mapping](file://lib/core/utils/app_utils.dart#L77-L99)
- [Failure hierarchy](file://lib/core/errors/failures.dart#L1-L85)
- [AppException hierarchy](file://lib/core/errors/exceptions.dart#L1-L80)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L82)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

### Dependency Injection Approach
Composition:
- Get.lazyPut configures constructor-injected instances.
- AuthRepositoryImpl receives AuthRemoteDataSource and AuthLocalDataSource.
- Controllers depend on use cases, which depend on the repository.

Bindings:
- [AuthBinding](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [InitialBinding](file://lib/app/bindings/initial_binding.dart#L26-L81)

Usage:
- [AuthController](file://lib/app/controllers/auth_controller.dart#L6-L9) injects LoginUseCase which resolves AuthRepository from the container.

Benefits:
- Testable: Replace implementations with mocks via DI.
- Maintainable: Clear boundaries between layers and single responsibility per component.
- Flexible: Easy to swap data sources or add new ones.

**Section sources**
- [auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L37)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L81)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)

### Method Implementations: Login, Logout, Caching, Authentication Status
- Login:
  - Remote login followed by local caching.
  - Returns Either<Failure, User>.
  - Path: [login](file://lib/data/repositories/auth_repository_impl.dart#L18-L34)

- Logout:
  - Clears cached user and token.
  - Returns Either<Failure, void>.
  - Path: [logout](file://lib/data/repositories/auth_repository_impl.dart#L60-L70)

- Cache User:
  - Converts domain User to UserModel and persists.
  - Returns Either<Failure, void>.
  - Path: [cacheUser](file://lib/data/repositories/auth_repository_impl.dart#L48-L58)

- Get Cached User:
  - Retrieves and returns cached UserModel.
  - Returns Either<Failure, User>.
  - Path: [getCachedUser](file://lib/data/repositories/auth_repository_impl.dart#L36-L46)

- Is Logged In:
  - Checks presence of cached user.
  - Returns Either<Failure, bool>.
  - Path: [isLoggedIn](file://lib/data/repositories/auth_repository_impl.dart#L72-L82)

Coordination flow:
```mermaid
flowchart TD
Start(["Repository Method Entry"]) --> TryOp["Try Operation"]
TryOp --> OpSuccess{"Operation Success?"}
OpSuccess --> |Yes| ReturnRight["Return Right(result)"]
OpSuccess --> |No| CatchAppEx["Catch AppException"]
CatchAppEx --> MapFailure["AppUtils.exceptionToFailure(...)"]
MapFailure --> ReturnLeft["Return Left(Failure)"]
TryOp --> CatchGeneric["Catch Generic Exception"]
CatchGeneric --> UnknownFail["Wrap in UnknownFailure"]
UnknownFail --> ReturnLeft
ReturnRight --> End(["Exit"])
ReturnLeft --> End
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L22-L33)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L82)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### Benefits for Testability, Maintainability, and Separation of Concerns
- Testability:
  - Repository can be mocked; pass mock AuthRemoteDataSource and AuthLocalDataSource to constructors.
  - Use DI to inject test doubles during unit tests.
- Maintainability:
  - Clear separation between domain, data, and core layers.
  - Single responsibility per component; changes localize to respective layers.
- Separation of Concerns:
  - Domain defines contracts; data implements them.
  - Core encapsulates error semantics and conversions.
  - Presentation layer remains agnostic of data source specifics.

[No sources needed since this section provides general guidance]

## Dependency Analysis
The repository depends on two data sources and core utilities. DI ensures loose coupling and easy substitution.

```mermaid
classDiagram
class AuthRepository {
<<interface>>
+login(username, password) Future~Either~Failure, User~~
+getCachedUser() Future~Either~Failure, User~~
+cacheUser(user) Future~Either~Failure, void~~
+logout() Future~Either~Failure, void~~
+isLoggedIn() Future~Either~Failure, bool~~
}
class AuthRepositoryImpl {
-AuthRemoteDataSource _remoteDataSource
-AuthLocalDataSource _localDataSource
+login(...)
+getCachedUser()
+cacheUser(...)
+logout()
+isLoggedIn()
}
class AuthRemoteDataSource {
<<interface>>
+login(username, password) Future~UserModel~
}
class AuthLocalDataSource {
<<interface>>
+getCachedUser() Future~UserModel~
+cacheUser(user) Future~void~
+clearCachedUser() Future~void~
+isLoggedIn() Future~bool~
+getToken() Future~String?~
}
AuthRepository <|.. AuthRepositoryImpl
AuthRepositoryImpl --> AuthRemoteDataSource
AuthRepositoryImpl --> AuthLocalDataSource
```

**Diagram sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)

**Section sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)

## Performance Considerations
- Minimize unnecessary network calls: Use getCachedUser and isLoggedIn to avoid redundant requests.
- Batch operations: Cache user immediately after successful login to reduce latency on subsequent loads.
- Error short-circuit: Early return on failure reduces wasted computation.
- Storage I/O: Keep cached payloads minimal; persist only essential fields.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common scenarios and resolutions:
- No cached user found:
  - Local data source throws CacheException; repository maps to CacheFailure.
  - Verify that login completed successfully and cacheUser was invoked.
  - Paths: [getCachedUser](file://lib/data/repositories/auth_repository_impl.dart#L36-L46), [CacheException](file://lib/core/errors/exceptions.dart#L34-L41)
- Network connectivity issues:
  - Remote data source throws NetworkException; repository maps to NetworkFailure.
  - Ensure device has connectivity and retry logic is implemented upstream.
  - Paths: [login](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65), [NetworkException](file://lib/core/errors/exceptions.dart#L25-L32)
- Unexpected server errors:
  - Remote data source throws ServerException; repository maps to ServerFailure.
  - Inspect status codes and messages; implement retry or fallback strategies.
  - Paths: [login](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65), [ServerException](file://lib/core/errors/exceptions.dart#L16-L23)
- Unknown failures:
  - Generic catch-all wraps error in UnknownFailure.
  - Log the underlying error and surface a user-friendly message.
  - Paths: [login](file://lib/data/repositories/auth_repository_impl.dart#L29-L33)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L29-L33)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L51-L65)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L41)

## Conclusion
The Repository Pattern implementation in the authentication data layer provides a clean, testable, and maintainable architecture. AuthRepositoryImpl centralizes coordination between remote and local data sources, enforces consistent error handling via Dartz Either and AppUtils, and integrates seamlessly with GetX dependency injection. This design improves separation of concerns, simplifies testing, and enables robust handling of diverse failure modes across network, cache, and domain layers.