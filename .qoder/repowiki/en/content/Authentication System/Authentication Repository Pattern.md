# Authentication Repository Pattern

<cite>
**Referenced Files in This Document**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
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
This document explains the Authentication Repository Pattern implemented in the project. It focuses on the AuthRepository interface contract, the AuthRepositoryImpl implementation, and how it coordinates between remote and local data sources. It also covers error handling strategies, dependency inversion via inversion of control, and how the pattern supports testability and mocking.

## Project Structure
The authentication flow spans three layers:
- Domain: Defines the AuthRepository interface and entities.
- Data: Implements the repository and data sources (remote and local).
- Presentation: Uses the repository via use cases and controllers.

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
subgraph "Presentation Layer"
AC["AuthController"]
AB["AuthBinding"]
end
AC --> AB
AB --> RI
RI --> RDS
RI --> LDS
RDSImpl --> RDS
LDSImpl --> LDS
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L1-L38)

## Core Components
- AuthRepository (interface): Declares the contract for authentication operations such as login, retrieving a cached user, caching a user, logout, and checking login status.
- AuthRepositoryImpl: Implements the AuthRepository contract and orchestrates calls to remote and local data sources.
- AuthRemoteDataSource (interface + implementation): Handles network requests for authentication.
- AuthLocalDataSource (interface + implementation): Manages local persistence for user and tokens.
- Error model: AppException and Failure define typed exceptions and failures for robust error handling.
- DI binding: AuthBinding wires dependencies using a dependency injection container.

Key responsibilities:
- Abstraction: Domain depends on AuthRepository, not on concrete data sources.
- Separation of concerns: Remote/local responsibilities are isolated.
- Testability: The repository can be mocked; data sources can be swapped or stubbed.

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L99)
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)

## Architecture Overview
The repository pattern enforces dependency inversion: higher-level modules (presentation/use cases) depend on the AuthRepository interface, while lower-level modules (data sources) implement it. AuthRepositoryImpl composes both remote and local data sources to provide cohesive authentication behavior.

```mermaid
classDiagram
class AuthRepository {
+login(username, password) Future<Either<Failure, User>>
+getCachedUser() Future<Either<Failure, User>>
+cacheUser(user) Future<Either<Failure, void>>
+logout() Future<Either<Failure, void>>
+isLoggedIn() Future<Either<Failure, bool>>
}
class AuthRepositoryImpl {
-_remoteDataSource : AuthRemoteDataSource
-_localDataSource : AuthLocalDataSource
+login(...)
+getCachedUser()
+cacheUser(...)
+logout()
+isLoggedIn()
}
class AuthRemoteDataSource {
+login(username, password) Future<UserModel>
}
class AuthRemoteDataSourceImpl {
-_dio : Dio
-_networkInfo : NetworkInfo
+login(...)
}
class AuthLocalDataSource {
+getCachedUser() Future<UserModel>
+cacheUser(user) Future<void>
+clearCachedUser() Future<void>
+isLoggedIn() Future<bool>
+getToken() Future<String?>
}
class AuthLocalDataSourceImpl {
-_storage : GetStorage
+getCachedUser()
+cacheUser(...)
+clearCachedUser()
+isLoggedIn()
+getToken()
}
AuthRepository <|.. AuthRepositoryImpl
AuthRemoteDataSource <|.. AuthRemoteDataSourceImpl
AuthLocalDataSource <|.. AuthLocalDataSourceImpl
AuthRepositoryImpl --> AuthRemoteDataSource : "uses"
AuthRepositoryImpl --> AuthLocalDataSource : "uses"
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)

## Detailed Component Analysis

### AuthRepository Interface Contract
- Purpose: Define the authentication operations that consumers (use cases/controllers) rely on.
- Methods:
  - login: Authenticate via remote, then persist locally; returns Either<Failure, User>.
  - getCachedUser: Retrieve user from local cache; returns Either<Failure, User>.
  - cacheUser: Persist a user entity locally; returns Either<Failure, void>.
  - logout: Clear local cache; returns Either<Failure, void>.
  - isLoggedIn: Check presence of cached user; returns Either<Failure, bool>.

Behavior expectations:
- All methods return Either<Failure, T> to unify success and error handling.
- Methods are asynchronous to support IO-bound operations.

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)

### AuthRepositoryImpl Implementation
Responsibilities:
- Compose remote and local data sources.
- Translate exceptions to domain failures.
- Coordinate side effects (network calls and local storage writes).

Implementation highlights:
- login: Calls remote login, then caches the returned model; wraps exceptions into failures.
- getCachedUser: Reads from local storage; handles missing cache gracefully.
- cacheUser: Persists user model and optional token.
- logout: Clears cached user and token.
- isLoggedIn: Checks for presence of cached user.

Error handling:
- Catches AppException and converts to Failure via AppUtils.exceptionToFailure.
- Catches generic errors and maps to UnknownFailure.
- Propagates Either<Failure, T> to callers.

Data source coordination:
- Remote-first for login; cache after successful network operation.
- Local-first for retrieval and status checks.

```mermaid
sequenceDiagram
participant C as "Caller"
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSourceImpl"
participant Local as "AuthLocalDataSourceImpl"
C->>Repo : "login(username, password)"
Repo->>Remote : "login(username, password)"
Remote-->>Repo : "UserModel"
Repo->>Local : "cacheUser(UserModel)"
Local-->>Repo : "void"
Repo-->>C : "Right(User)"
```

**Diagram sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)

### Remote Data Source: AuthRemoteDataSourceImpl
Responsibilities:
- Enforce network connectivity via NetworkInfo.
- Perform HTTP login using Dio.
- Parse JSON response into UserModel.
- Convert Dio exceptions into typed AppException variants.

Error handling:
- Maps connection timeouts, network errors, and bad responses to specific exceptions.
- Throws ServerException for non-200 responses.

```mermaid
flowchart TD
Start(["login()"]) --> CheckNet["Check network connectivity"]
CheckNet --> Request["POST to login endpoint"]
Request --> Status{"HTTP 200?"}
Status --> |Yes| Parse["Parse JSON to UserModel"]
Parse --> ReturnOk["Return UserModel"]
Status --> |No| ThrowSE["Throw ServerException"]
Request --> CatchDio{"DioException?"}
CatchDio --> |Yes| MapErr["Map to NetworkException/ServerException"]
MapErr --> ThrowMapped["Throw mapped exception"]
CatchDio --> |No| ThrowSE
```

**Diagram sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L66)

### Local Data Source: AuthLocalDataSourceImpl
Responsibilities:
- Read/write user JSON to persistent storage.
- Manage token separately.
- Provide login status and token retrieval.

Error handling:
- Throws CacheException when no cached user exists.

**Section sources**
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L61)

### Error Model and Conversion
- AppException hierarchy defines typed exceptions for network, server, cache, unauthorized, not-found, timeout, validation, and unknown scenarios.
- Failure hierarchy mirrors these categories for the domain.
- AppUtils.exceptionToFailure maps AppException to Failure consistently.

```mermaid
classDiagram
class AppException {
+String message
+int? statusCode
+String? errorCode
}
class ServerException
class NetworkException
class CacheException
class UnauthorizedException
class NotFoundException
class TimeoutException
class ValidationException
class Failure {
+String message
+String? code
}
class ServerFailure
class NetworkFailure
class CacheFailure
class UnauthorizedFailure
class NotFoundFailure
class TimeoutFailure
class ValidationFailure
class UnknownFailure
AppException <|-- ServerException
AppException <|-- NetworkException
AppException <|-- CacheException
AppException <|-- UnauthorizedException
AppException <|-- NotFoundException
AppException <|-- TimeoutException
AppException <|-- ValidationException
Failure <|-- ServerFailure
Failure <|-- NetworkFailure
Failure <|-- CacheFailure
Failure <|-- UnauthorizedFailure
Failure <|-- NotFoundFailure
Failure <|-- TimeoutFailure
Failure <|-- ValidationFailure
Failure <|-- UnknownFailure
```

**Diagram sources**
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L125)

### Dependency Injection and Binding
- AuthBinding registers:
  - Network clients and helpers (Dio, GetStorage, Connectivity, NetworkInfo).
  - Data sources (AuthRemoteDataSourceImpl, AuthLocalDataSourceImpl).
  - Repository (AuthRepositoryImpl).
  - Use case and controller.
- This setup enables dependency inversion: higher-level modules depend only on abstractions.

**Section sources**
- [lib/app/bindings/auth_binding.dart](file://lib/app/bindings/auth_binding.dart#L14-L36)

### Presentation Usage
- AuthController uses LoginUseCase (which depends on AuthRepository) to perform login.
- The controller receives Either<Failure, User> and updates UI state accordingly.

**Section sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)

## Dependency Analysis
- Domain depends on AuthRepository (inversion of control).
- Data implements AuthRepository and composes AuthRemoteDataSource and AuthLocalDataSource.
- Presentation depends on AuthRepository via use cases/controllers.
- DI container wires implementations lazily.

```mermaid
graph LR
AC["AuthController"] --> UC["LoginUseCase"]
UC --> AR["AuthRepository (interface)"]
AR --> RI["AuthRepositoryImpl"]
RI --> RDS["AuthRemoteDataSource"]
RI --> LDS["AuthLocalDataSource"]
RDS --> RDSImpl["AuthRemoteDataSourceImpl"]
LDS --> LDSImpl["AuthLocalDataSourceImpl"]
```

**Diagram sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L6-L9)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)

**Section sources**
- [lib/app/controllers/auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)

## Performance Considerations
- Prefer local reads for quick status checks (isLoggedIn) to avoid network overhead.
- Cache user data locally after successful login to minimize repeated network calls.
- Use lazy initialization for dependencies to reduce startup cost.
- Minimize JSON serialization/deserialization overhead by caching only necessary fields.

## Troubleshooting Guide
Common issues and resolutions:
- No cached user found: getCachedUser throws CacheException; ensure login succeeded and cacheUser was called.
- Network errors during login: AuthRemoteDataSource maps Dio errors to NetworkException or ServerException; verify connectivity and endpoint availability.
- Unexpected failures: AppUtils.exceptionToFailure maps AppException to Failure; inspect failure type and code to diagnose root cause.
- Logout not reflected: Ensure clearCachedUser is invoked and UI observes reactive state changes.

**Section sources**
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L34)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L51-L64)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L61-L70)

## Conclusion
The Authentication Repository Pattern cleanly separates concerns, improves testability, and enforces dependency inversion. AuthRepositoryImpl coordinates remote and local data sources, centralizes error translation, and exposes a stable interface to presentation and use cases. This design makes it straightforward to mock the repository for unit tests and swap implementations without affecting higher-level modules.