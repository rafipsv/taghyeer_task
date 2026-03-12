# User Entities and Models

<cite>
**Referenced Files in This Document**
- [user.dart](file://lib/domain/entities/user.dart)
- [user_model.dart](file://lib/data/models/user_model.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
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
This document explains the User domain entity and the UserModel DTO used for API communication. It covers the structure and business logic of the domain entity, the serialization and deserialization mechanisms of the data model, the rationale for maintaining separate representations, validation and transformation patterns, immutability and equality semantics, and practical usage across layers of the application.

## Project Structure
The User-related code spans three layers:
- Domain: defines the immutable User entity with derived properties and copy semantics.
- Data: defines the UserModel DTO with JSON conversion and mapping from the domain entity.
- Presentation: consumes the domain entity via controllers and use cases, while interacting with data sources through repositories.

```mermaid
graph TB
subgraph "Domain"
D_User["User (entity)"]
D_Repo["AuthRepository"]
D_Usecase["LoginUseCase"]
end
subgraph "Data"
DT_Model["UserModel (DTO)"]
DT_Remote["AuthRemoteDataSource"]
DT_Local["AuthLocalDataSource"]
DT_RepoImpl["AuthRepositoryImpl"]
end
subgraph "Presentation"
P_Controller["AuthController"]
P_LoginScreen["LoginScreen"]
P_MainScreen["MainScreen"]
end
D_Usecase --> D_Repo
D_Repo --> DT_RepoImpl
DT_RepoImpl --> DT_Remote
DT_RepoImpl --> DT_Local
DT_Remote --> DT_Model
DT_Local --> DT_Model
DT_RepoImpl --> D_User
DT_Model --> D_User
P_Controller --> D_Usecase
P_LoginScreen --> P_Controller
P_MainScreen --> P_Controller
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)

## Core Components
- User (domain entity): Immutable record-like structure with required and optional fields, a derived property for full name, and a copyWith method for functional updates.
- UserModel (data model): Extends the domain User to add JSON conversion factories and mapping from the domain entity, enabling serialization/deserialization for API and storage.

Key characteristics:
- Immutability: All fields are final, ensuring the domain entity is immutable.
- Equality: Dart’s default equality compares by identity; the domain does not override equality. This is acceptable for immutable records used as identifiers or DTOs.
- Copy semantics: copyWith returns a new User with selectively updated fields, preserving immutability.

Validation and transformation:
- Validation is performed in the presentation layer (form validators).
- Transformation occurs via UserModel.fromJson for incoming API data and UserModel.toJson for outgoing payloads.
- Mapping from domain to data model is done via UserModel.fromEntity.

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)

## Architecture Overview
The login flow demonstrates the separation of concerns:
- Presentation layer triggers a use case.
- Use case delegates to a repository interface.
- Repository implementation orchestrates remote and local data sources.
- Remote data source parses JSON into UserModel.
- Local data source caches UserModel as JSON.
- Controllers expose the domain User to UI widgets.

```mermaid
sequenceDiagram
participant UI as "LoginScreen"
participant Ctrl as "AuthController"
participant Usec as "LoginUseCase"
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSourceImpl"
participant Local as "AuthLocalDataSourceImpl"
UI->>Ctrl : "Submit credentials"
Ctrl->>Usec : "call(username, password)"
Usec->>Repo : "login(username, password)"
Repo->>Remote : "login(username, password)"
Remote->>Remote : "Dio.post(...) -> JSON"
Remote-->>Repo : "UserModel.fromJson(JSON)"
Repo->>Local : "cacheUser(UserModel)"
Local-->>Repo : "void"
Repo-->>Usec : "Right(User)"
Usec-->>Ctrl : "User"
Ctrl-->>UI : "Navigate on success"
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L58-L81)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L43)

## Detailed Component Analysis

### Domain Entity: User
- Purpose: Represents a user in the business logic layer. Immutable, with a convenience computed property for full name and a functional copy mechanism.
- Properties: id, username, email, firstName, lastName, gender, image, plus optional token and refreshToken.
- Business logic:
  - fullName: concatenation of firstName and lastName.
  - copyWith: constructs a new User with selectively overridden fields, preserving immutability.

Immutability and equality:
- All fields are final; the entity is immutable.
- No custom equality override; default identity equality applies.

Usage patterns:
- Pass around as a stable identifier and display model within the domain and presentation layers.
- Use copyWith to derive updated states without mutating existing instances.

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Data Model: UserModel
- Purpose: A DTO tailored for API and storage boundaries. Extends the domain User to inherit immutable fields and adds JSON conversion capabilities.
- Serialization/deserialization:
  - fromJson: constructs a UserModel from a JSON map.
  - toJson: serializes a UserModel to a JSON map.
- Mapping:
  - fromEntity: converts a domain User to a UserModel for persistence or transport.

Why separate representations?
- Domain: immutable, business-focused, and framework-agnostic.
- Data: JSON-compatible, handles nullable fields gracefully, and encapsulates serialization logic.

**Section sources**
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)

### Repository Layer: AuthRepository and AuthRepositoryImpl
- AuthRepository: abstract contract exposing login, caching, and auth status checks returning the domain User.
- AuthRepositoryImpl:
  - Delegates remote login to AuthRemoteDataSource, caches via AuthLocalDataSource.
  - Converts between domain User and data-layer UserModel during caching and persistence.
  - Wraps exceptions into domain failures using Either.

Mapping highlights:
- cacheUser(User) -> UserModel.fromEntity(user) -> cache.
- getCachedUser() -> returns UserModel, but repository exposes User to callers.

**Section sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)

### Data Sources: AuthRemoteDataSource and AuthLocalDataSource
- AuthRemoteDataSourceImpl:
  - Performs HTTP POST with JSON payload.
  - Parses successful responses into UserModel via fromJson.
  - Translates Dio exceptions into domain exceptions.
- AuthLocalDataSourceImpl:
  - Reads/writes JSON strings to persistent storage.
  - Uses UserModel.toJson and UserModel.fromJson for caching and retrieval.

JSON conversion patterns:
- Outgoing: UserModel.toJson() produces a map suitable for API payloads.
- Incoming: UserModel.fromJson(map) reconstructs a typed model from server responses.

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)

### Use Case and Presentation Layers
- LoginUseCase: Thin orchestration of the repository operation, returning Either<Failure, User>.
- AuthController:
  - Validates form inputs in the presentation layer.
  - Executes the use case and manages loading/error/UI state.
  - Exposes Rx<User?> for reactive UI updates.
- LoginScreen and MainScreen: UI surfaces that trigger actions and render state.

Validation examples:
- Username length validation in the controller ensures minimum length before submission.
- Password length validation similarly guards against short inputs.

Transformation examples:
- Domain to DTO mapping: UserModel.fromEntity(user) when caching.
- DTO to domain: repository returns User; presentation receives User.

**Section sources**
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [main_screen.dart](file://lib/presentation/screens/main/main_screen.dart#L1-L70)

## Dependency Analysis
The following diagram shows how components depend on each other and how data moves across layers.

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
class UserModel {
+fromJson(json)
+toJson()
+fromEntity(user)
}
class AuthRepository {
<<abstract>>
+login(...)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class AuthRepositoryImpl {
-AuthRemoteDataSource _remoteDataSource
-AuthLocalDataSource _localDataSource
+login(...)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class AuthRemoteDataSource {
<<abstract>>
+login(...)
}
class AuthRemoteDataSourceImpl {
-Dio _dio
-NetworkInfo _networkInfo
+login(...)
}
class AuthLocalDataSource {
<<abstract>>
+getCachedUser()
+cacheUser(user)
+clearCachedUser()
+isLoggedIn()
+getToken()
}
class AuthLocalDataSourceImpl {
-GetStorage _storage
+getCachedUser()
+cacheUser(user)
+clearCachedUser()
+isLoggedIn()
+getToken()
}
class LoginUseCase {
-AuthRepository _repository
+call(username, password)
}
class AuthController {
-LoginUseCase _loginUseCase
+login()
+validateUsername(value)
+validatePassword(value)
}
UserModel --|> User : "extends"
AuthRepositoryImpl ..|> AuthRepository
AuthRemoteDataSourceImpl ..|> AuthRemoteDataSource
AuthLocalDataSourceImpl ..|> AuthLocalDataSource
AuthRepositoryImpl --> AuthRemoteDataSource
AuthRepositoryImpl --> AuthLocalDataSource
LoginUseCase --> AuthRepository
AuthController --> LoginUseCase
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Performance Considerations
- Prefer immutable domain entities to avoid defensive copying and reduce mutation overhead.
- Use copyWith for incremental state updates to minimize allocations compared to recreating entire objects.
- Cache serialized JSON (UserModel.toJson) to disk to avoid repeated parsing costs.
- Keep DTO conversions localized (fromJson/toJson/fromEntity) to simplify maintenance and testing.

## Troubleshooting Guide
Common issues and resolutions:
- JSON parsing errors:
  - Ensure fromJson handles missing keys by providing safe defaults.
  - Validate server responses and handle non-200 statuses appropriately.
- Caching inconsistencies:
  - Verify that UserModel.toJson includes optional fields consistently.
  - Clear cached token and user entries together to prevent stale state.
- Authentication flow failures:
  - Confirm repository wraps exceptions into domain failures.
  - Check that the controller displays failure messages and disables loading states.

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L43-L65)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L26-L43)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L22-L34)

## Conclusion
The User domain entity and UserModel DTO provide a clean separation between business logic and transport/storage concerns. The domain remains immutable and focused on behavior, while the data layer handles JSON conversion and persistence. The repository and data sources coordinate the flow, ensuring robust validation, transformation, and caching. This design supports scalability, testability, and maintainability across the application layers.