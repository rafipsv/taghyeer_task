# Repository Interfaces

<cite>
**Referenced Files in This Document**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)
- [lib/presentation/screens/auth/login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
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
This document explains the repository interface definitions in the Domain Layer, focusing on the AuthRepository contract. It covers responsibilities, method signatures, and the separation of concerns enabled by the repository pattern. It also documents how the Domain Layer abstracts data access, how the Data Layer implements the contract, and how business logic (use cases) depends on the interface rather than concrete implementations. Testing strategies, mock implementations, and interface evolution patterns are included to help maintain clean architecture while enabling flexibility and testability.

## Project Structure
The repository pattern is implemented across three layers:
- Domain Layer: Defines the AuthRepository interface and business entities.
- Data Layer: Implements AuthRepository and composes remote and local data sources.
- Presentation Layer: Uses controllers and views to trigger use cases that depend on the repository.

```mermaid
graph TB
subgraph "Domain Layer"
DR["AuthRepository (interface)"]
UE["User entity"]
UC["LoginUseCase"]
end
subgraph "Data Layer"
DI["AuthRepositoryImpl (implements AuthRepository)"]
RDS["AuthRemoteDataSource (interface)"]
LDS["AuthLocalDataSource (interface)"]
RDSI["AuthRemoteDataSourceImpl"]
LDSI["AuthLocalDataSourceImpl"]
end
subgraph "Presentation Layer"
LS["LoginScreen"]
end
UC --> DR
DI --> DR
DI --> RDS
DI --> LDS
RDSI --> RDS
LDSI --> LDS
LS --> UC
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [lib/presentation/screens/auth/login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L163)

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [lib/presentation/screens/auth/login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)

## Core Components
- AuthRepository (Domain): Declares the contract for authentication operations. Methods return Either<Failure, T> to unify success and failure handling.
- AuthRepositoryImpl (Data): Implements the AuthRepository contract by orchestrating remote and local data sources.
- Entities: User model used across layers to represent domain data.
- Use Cases: Business logic that depends on AuthRepository via constructor injection.
- Error Handling: Failure and AppException hierarchies convert runtime errors into typed failures.

Responsibilities and boundaries:
- Domain: Defines WHAT operations are needed (login, cache, logout, isLoggedIn).
- Data: Defines HOW operations are performed (remote/local data sources).
- Presentation: Calls use cases; does not depend on data source specifics.

Benefits of the repository pattern:
- Abstraction: Business logic depends on interfaces, not concrete implementations.
- Testability: Replace implementations with mocks for unit tests.
- Flexibility: Swap data sources without changing use cases.
- Separation of concerns: Business logic remains independent of data access details.

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L125)

## Architecture Overview
The AuthRepository interface defines the Domain’s authentication contract. The Data Layer implements this contract using two data sources:
- Remote data source: Handles network requests and responses.
- Local data source: Manages caching and persistence.

```mermaid
classDiagram
class AuthRepository {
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
<<abstract>>
+login(username, password) Future~UserModel~
}
class AuthLocalDataSource {
<<abstract>>
+getCachedUser() Future~UserModel~
+cacheUser(user) Future~void~
+clearCachedUser() Future~void~
+isLoggedIn() Future~bool~
+getToken() Future~String?~
}
class AuthRemoteDataSourceImpl {
-Dio _dio
-NetworkInfo _networkInfo
+login(...)
}
class AuthLocalDataSourceImpl {
-GetStorage _storage
+getCachedUser()
+cacheUser(...)
+clearCachedUser()
+isLoggedIn()
+getToken()
}
AuthRepository <|.. AuthRepositoryImpl
AuthRepositoryImpl --> AuthRemoteDataSource
AuthRepositoryImpl --> AuthLocalDataSource
AuthRemoteDataSource <|.. AuthRemoteDataSourceImpl
AuthLocalDataSource <|.. AuthLocalDataSourceImpl
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)

## Detailed Component Analysis

### AuthRepository Interface Contract
- Purpose: Define the authentication operations the Domain Layer requires.
- Method signatures:
  - login: Takes username and password, returns Either<Failure, User>.
  - getCachedUser: Returns Either<Failure, User>.
  - cacheUser: Stores a User locally, returns Either<Failure, void>.
  - logout: Clears cached user, returns Either<Failure, void>.
  - isLoggedIn: Returns Either<Failure, bool>.
- Responsibility boundaries:
  - The Domain does not care about HTTP clients, databases, or storage mechanisms.
  - The Data Layer handles all transport and persistence details.

Implementation notes:
- Methods return Future<Either<Failure, T>> to centralize error handling and avoid throwing exceptions in the Domain.
- The interface is stateless and focused on operations.

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)

### AuthRepositoryImpl Implementation
- Responsibilities:
  - Compose remote and local data sources.
  - Translate exceptions to typed Failures using AppUtils.
  - Convert between domain entities and data models.
- Key behaviors:
  - login: Calls remote login, caches the returned user model, and returns the domain User.
  - getCachedUser: Reads from local storage and maps to domain User.
  - cacheUser: Converts domain User to UserModel and writes to storage.
  - logout: Removes cached user and token.
  - isLoggedIn: Checks presence of cached user.
- Error handling:
  - Catches AppException and converts to Failure via AppUtils.exceptionToFailure.
  - Catches unexpected errors and wraps them in UnknownFailure.

```mermaid
sequenceDiagram
participant View as "LoginScreen"
participant UseCase as "LoginUseCase"
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSourceImpl"
participant Local as "AuthLocalDataSourceImpl"
View->>UseCase : call(username, password)
UseCase->>Repo : login(username, password)
Repo->>Remote : login(username, password)
Remote-->>Repo : UserModel
Repo->>Local : cacheUser(UserModel)
Repo-->>UseCase : Right(User)
UseCase-->>View : Either<Failure, User>
```

**Diagram sources**
- [lib/presentation/screens/auth/login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L6-L163)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L45)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L37-L43)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)

### Data Sources
- AuthRemoteDataSource (abstract):
  - login: Performs network request and validates response.
  - Throws NetworkException or ServerException on errors.
- AuthRemoteDataSourceImpl:
  - Uses Dio and NetworkInfo to perform HTTP calls.
  - Converts DioException to AppException via AppUtils.handleDioError.
- AuthLocalDataSource (abstract):
  - getCachedUser, cacheUser, clearCachedUser, isLoggedIn, getToken.
- AuthLocalDataSourceImpl:
  - Uses GetStorage for JSON serialization and retrieval.

```mermaid
flowchart TD
Start(["login(username,password)"]) --> CheckNet["Check network connectivity"]
CheckNet --> CallAPI["POST to login endpoint"]
CallAPI --> StatusOK{"Status 200?"}
StatusOK --> |Yes| Parse["Parse JSON to UserModel"]
StatusOK --> |No| ThrowServer["Throw ServerException"]
Parse --> Cache["Cache UserModel in storage"]
Cache --> ReturnUser["Return UserModel"]
ThrowServer --> CatchEx["Catch AppException"]
CatchEx --> Convert["Convert to Failure via AppUtils"]
ReturnUser --> End(["Done"])
Convert --> End
```

**Diagram sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L37-L43)

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L62)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L125)

### Entities and Use Cases
- User entity:
  - Immutable fields representing a user profile.
  - Utility methods like fullName and copyWith support functional updates.
- LoginUseCase:
  - Accepts AuthRepository via constructor injection.
  - Delegates to repository.login and returns the result unchanged.

```mermaid
classDiagram
class User {
+int id
+String username
+String email
+String firstName
+String lastName
+String gender
+String image
+String? token
+String? refreshToken
+fullName
+copyWith(...)
}
class LoginUseCase {
-AuthRepository _repository
+call(username, password) Future~Either~Failure, User~~
}
LoginUseCase --> AuthRepository : "depends on"
User <.. AuthRepositoryImpl : "returns"
```

**Diagram sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)

**Section sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

### Integration with Data Layer Implementations
- Dependency injection:
  - AuthRepositoryImpl receives AuthRemoteDataSource and AuthLocalDataSource through constructor injection.
- Composition:
  - Remote data source handles network logic.
  - Local data source manages persistence and session state.
- Mapping:
  - Domain entity User is mapped to/from data model UserModel during caching and login.

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L18)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L23)

### Testing Strategies and Mock Implementations
- Unit testing:
  - Inject a mock AuthRepository into use cases to isolate business logic.
  - Verify calls to repository methods and returned Either values.
- Integration testing:
  - Use AuthRepositoryImpl with stubbed data sources to test end-to-end flows.
- Mock expectations:
  - Simulate success and failure scenarios by returning Right(...) or Left(...) with appropriate Failure types.
- Interface evolution:
  - Add new methods to AuthRepository with default implementations in a separate branch or feature flag.
  - Keep existing consumers unaffected until they opt-in to new behavior.

[No sources needed since this section provides general guidance]

### Repository Pattern Benefits, Abstraction Principles, and Dependency Inversion
- Abstraction: Domain defines the contract; Data implements it.
- Dependency Inversion: High-level modules (use cases) depend on abstractions, not concrete implementations.
- Testability: Easy to swap implementations for testing.
- Maintainability: Changes to data access do not ripple into business logic.

[No sources needed since this section provides general guidance]

## Dependency Analysis
The Domain Layer depends on the AuthRepository interface. The Data Layer implements the interface and depends on abstract data sources. Presentation Layer depends on use cases, which depend on the repository interface.

```mermaid
graph LR
Domain["Domain Layer"] --> |depends on| RepoIF["AuthRepository (interface)"]
Data["Data Layer"] --> |implements| RepoIF
Data --> RemoteIF["AuthRemoteDataSource (interface)"]
Data --> LocalIF["AuthLocalDataSource (interface)"]
Presentation["Presentation Layer"] --> UseCases["UseCases"]
UseCases --> RepoIF
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)

**Section sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [lib/domain/usecases/login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)

## Performance Considerations
- Minimize network calls: Prefer getCachedUser and isLoggedIn checks before remote operations.
- Efficient caching: Use lightweight JSON serialization and avoid unnecessary writes.
- Error short-circuit: Convert exceptions early to avoid repeated retries on known failure modes.
- Asynchronous composition: Ensure repository methods compose futures efficiently without blocking.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Network failures:
  - Symptoms: Login fails with network-related messages.
  - Resolution: Verify connectivity and retry logic; ensure AppException is converted to NetworkFailure.
- Server errors:
  - Symptoms: Unexpected HTTP responses or timeouts.
  - Resolution: Inspect status codes and map to ServerFailure; log error codes for diagnostics.
- Cache misses:
  - Symptoms: getCachedUser throws cache-related exception.
  - Resolution: Handle CacheException in the repository and fall back to remote login or prompt re-authentication.
- Unknown errors:
  - Symptoms: Unhandled exceptions lead to UnknownFailure.
  - Resolution: Log stack traces and expand exception mapping in AppUtils.exceptionToFailure.

**Section sources**
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L29-L33)

## Conclusion
The AuthRepository interface cleanly separates business logic from data access. By depending on an abstraction, use cases remain stable while the Data Layer evolves. The implementation demonstrates robust error handling, clear composition of remote and local data sources, and seamless integration with the presentation layer. This pattern supports testability, maintainability, and scalable evolution of the authentication feature.