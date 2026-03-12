# Data Sources Implementation

<cite>
**Referenced Files in This Document**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [user_model.dart](file://lib/data/models/user_model.dart)
- [user.dart](file://lib/domain/entities/user.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [network_info.dart](file://lib/core/network/network_info.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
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
This document explains the Data Sources implementation for authentication, covering both remote and local access patterns. It documents the AuthRemoteDataSource interface and its HTTP-based implementation, including endpoint integration, request/response handling, and network error management. It also documents the AuthLocalDataSource interface and its implementation for local user caching using GetStorage, including data serialization, session persistence, and cached data retrieval. Finally, it explains the abstraction layer that enables seamless switching between remote and local data access via the AuthRepository implementation.

## Project Structure
The authentication data layer is organized into three primary areas:
- Data sources: Remote and local authentication data access interfaces and implementations
- Domain: Entities and repository abstractions
- Models: Data transfer objects mapping to domain entities
- Core: Constants, exceptions, failures, network info, and utilities

```mermaid
graph TB
subgraph "Domain Layer"
D_User["User (domain/entity)"]
D_AuthRepo["AuthRepository (interface)"]
end
subgraph "Data Layer"
M_UserModel["UserModel (data model)"]
DS_Remote["AuthRemoteDataSource (interface)"]
DS_Local["AuthLocalDataSource (interface)"]
Repo_Impl["AuthRepositoryImpl (implements AuthRepository)"]
end
subgraph "Core Layer"
Const_API["ApiEndpoints"]
Const_App["AppConstants"]
Net_Info["NetworkInfo"]
Ex["Exceptions"]
Fl["Failures"]
Utils["AppUtils"]
end
D_AuthRepo --> Repo_Impl
Repo_Impl --> DS_Remote
Repo_Impl --> DS_Local
DS_Remote --> Const_API
DS_Remote --> Net_Info
DS_Remote --> Ex
DS_Remote --> Fl
DS_Remote --> Utils
DS_Local --> Const_App
DS_Local --> Ex
DS_Local --> Fl
M_UserModel --> D_User
Repo_Impl --> M_UserModel
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L18)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L14)
- [user.dart](file://lib/domain/entities/user.dart#L1-L22)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L17)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L23)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [network_info.dart](file://lib/core/network/network_info.dart#L4-L7)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L124)

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [main.dart](file://lib/main.dart#L1-L54)

## Core Components
- AuthRemoteDataSource: Defines the contract for remote authentication, specifically the login operation that sends credentials to an API endpoint and returns a user model.
- AuthRemoteDataSourceImpl: Implements remote login using Dio, integrates with NetworkInfo for connectivity checks, handles HTTP-specific errors via DioException, and converts server responses to UserModel.
- AuthLocalDataSource: Defines the contract for local user caching and session management, including retrieving, caching, clearing, checking login status, and token retrieval.
- AuthLocalDataSourceImpl: Implements local caching using GetStorage, serializes/deserializes UserModel to/from JSON, persists tokens separately, and throws CacheException when no cached user exists.
- AuthRepositoryImpl: Provides the business-facing repository that orchestrates remote and local data access, returning Either<Failure, T> results and delegating to data sources.
- UserModel: Data model representing a user with serialization support and conversion from domain User.
- Exceptions and Failures: Centralized exception hierarchy and failure types for robust error propagation.
- NetworkInfo: Abstraction for connectivity checks and enforcement.
- AppUtils: Utility for converting Dio errors to AppException and AppException to Failure.

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L66)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L61)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L57)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [network_info.dart](file://lib/core/network/network_info.dart#L4-L29)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L99)

## Architecture Overview
The authentication flow follows a layered architecture:
- Presentation requests authentication via the repository.
- Repository attempts remote login first, then caches the result locally.
- Local data source manages persisted user data and tokens.
- NetworkInfo ensures connectivity before remote operations.
- Exceptions are normalized to failures for consistent handling.

```mermaid
sequenceDiagram
participant UI as "Presentation Layer"
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSourceImpl"
participant Net as "NetworkInfo"
participant API as "HTTP API"
participant Local as "AuthLocalDataSourceImpl"
UI->>Repo : "login(username, password)"
Repo->>Remote : "login(username, password)"
Remote->>Net : "checkConnection()"
Net-->>Remote : "connected?"
Remote->>API : "POST /auth/login"
API-->>Remote : "HTTP 200 + user payload"
Remote-->>Repo : "UserModel"
Repo->>Local : "cacheUser(UserModel)"
Local-->>Repo : "success"
Repo-->>UI : "Right(User)"
Note over Remote,Local : "On error, exceptions are caught and mapped to Failure"
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L7)

## Detailed Component Analysis

### AuthRemoteDataSource and AuthRemoteDataSourceImpl
- Purpose: Encapsulate HTTP-based authentication against a predefined endpoint.
- Endpoint integration: Uses ApiEndpoints.login to construct the URL and sends credentials plus an expiration parameter.
- Request/response handling:
  - Sends a POST request with JSON headers.
  - On HTTP 200, parses the response into UserModel.
  - On non-200 responses, throws a ServerException with extracted message and status.
- Network error management:
  - Calls NetworkInfo.checkConnection() prior to request.
  - Converts DioException types to appropriate AppException variants.
  - Throws NetworkException for connectivity errors/timeouts.
  - Wraps unexpected errors in ServerException.

```mermaid
flowchart TD
Start(["login() called"]) --> CheckNet["Call NetworkInfo.checkConnection()"]
CheckNet --> PostReq["POST to ApiEndpoints.login"]
PostReq --> RespOK{"HTTP 200?"}
RespOK --> |Yes| Parse["Parse JSON to UserModel"]
Parse --> ReturnUser["Return UserModel"]
RespOK --> |No| ServerErr["Throw ServerException"]
PostReq --> CatchDio{"DioException?"}
CatchDio --> |Yes| MapDio["Map to NetworkException/ServerException"]
MapDio --> ThrowEx["Rethrow AppException"]
CatchDio --> |No| GenericErr["Wrap in ServerException"]
GenericErr --> ThrowEx
ThrowEx --> End(["Exit"])
ReturnUser --> End
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L7)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L41)

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L66)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)

### AuthLocalDataSource and AuthLocalDataSourceImpl
- Purpose: Persist and retrieve user sessions locally using GetStorage.
- Data serialization: Serializes UserModel.toJson() to JSON and stores under AppConstants.userKey; stores token under AppConstants.tokenKey when present.
- Session persistence:
  - cacheUser writes user JSON and optional token.
  - getCachedUser reads JSON and deserializes to UserModel; throws CacheException if missing.
  - clearCachedUser removes both user and token keys.
  - isLoggedIn checks presence of user JSON.
  - getToken retrieves stored token.
- Error handling: Throws CacheException when no cached user is found.

```mermaid
flowchart TD
StartLocal(["cacheUser(user)"]) --> Serialize["Encode UserModel.toJson()"]
Serialize --> WriteUser["Write to GetStorage under userKey"]
WriteUser --> HasToken{"user.token != null?"}
HasToken --> |Yes| WriteToken["Write token to tokenKey"]
HasToken --> |No| SkipToken["Skip token write"]
WriteToken --> DoneLocal(["Done"])
SkipToken --> DoneLocal
subgraph "Retrieval"
ReadUser["Read userKey from GetStorage"]
ReadUser --> Found{"Found?"}
Found --> |Yes| Decode["Decode JSON to Map"]
Decode --> ToModel["Construct UserModel.fromJson()"]
ToModel --> ReturnModel["Return UserModel"]
Found --> |No| ThrowCache["Throw CacheException"]
end
```

**Diagram sources**
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L60)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L8-L10)
- [user_model.dart](file://lib/data/models/user_model.dart#L30-L42)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L34-L41)

**Section sources**
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L61)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

### AuthRepositoryImpl: Abstraction and Orchestration
- Purpose: Provide a unified interface for authentication operations while delegating to remote and local data sources.
- Methods:
  - login: Calls remote login, then caches the returned UserModel locally; wraps exceptions to Failure via AppUtils.exceptionToFailure.
  - getCachedUser: Retrieves UserModel from local cache; maps exceptions to Failure.
  - cacheUser: Persists a domain User by converting to UserModel and writing to local storage.
  - logout: Clears cached user and token.
  - isLoggedIn: Delegates to local data source.
- Error handling: Catches AppException and converts to Failure; catches generic exceptions and returns UnknownFailure.

```mermaid
classDiagram
class AuthRepository {
<<interface>>
+login(username, password)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class AuthRepositoryImpl {
-remoteDataSource : AuthRemoteDataSource
-localDataSource : AuthLocalDataSource
+login(...)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class AuthRemoteDataSource {
<<interface>>
+login(username, password)
}
class AuthLocalDataSource {
<<interface>>
+getCachedUser()
+cacheUser(user)
+clearCachedUser()
+isLoggedIn()
+getToken()
}
AuthRepository <|.. AuthRepositoryImpl
AuthRepositoryImpl --> AuthRemoteDataSource
AuthRepositoryImpl --> AuthLocalDataSource
```

**Diagram sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L12)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L18)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### Data Models and Entity Mapping
- UserModel extends User and provides:
  - fromJson: constructs a UserModel from a JSON map.
  - toJson: serializes UserModel to a JSON map.
  - fromEntity: converts a domain User to UserModel for persistence.
- User (domain): Immutable representation of a user with convenience getters and copyWith.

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
+fullName() String
+copyWith(...) User
}
class UserModel {
+fromJson(json) UserModel
+toJson() Map
+fromEntity(user) UserModel
}
UserModel --|> User : "extends"
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L57)

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)

### Error Handling Strategy
- Exceptions:
  - NetworkException: thrown when connectivity is unavailable.
  - ServerException: thrown for HTTP errors or invalid responses.
  - CacheException: thrown when cached user is missing.
  - UnauthorizedException, NotFoundException, TimeoutException, ValidationException: specialized exceptions for various scenarios.
- Failures:
  - NetworkFailure, ServerFailure, CacheFailure, UnauthorizedFailure, NotFoundFailure, TimeoutFailure, ValidationFailure, UnknownFailure.
- Mapping:
  - AppUtils.handleDioError maps DioException to AppException.
  - AppUtils.exceptionToFailure maps AppException to Failure for UI consumption.

```mermaid
flowchart TD
ExStart["AppException thrown"] --> TypeCheck{"Type of AppException?"}
TypeCheck --> |NetworkException| MapNet["Map to NetworkFailure"]
TypeCheck --> |ServerException| MapServer["Map to ServerFailure(code)"]
TypeCheck --> |UnauthorizedException| MapUnauth["Map to UnauthorizedFailure"]
TypeCheck --> |NotFoundException| MapNotFound["Map to NotFoundFailure"]
TypeCheck --> |TimeoutException| MapTimeout["Map to TimeoutFailure"]
TypeCheck --> |CacheException| MapCache["Map to CacheFailure"]
TypeCheck --> |ValidationException| MapValid["Map to ValidationFailure"]
TypeCheck --> |Other| MapUnknown["Map to UnknownFailure"]
MapNet --> EndEx["Failure propagated"]
MapServer --> EndEx
MapUnauth --> EndEx
MapNotFound --> EndEx
MapTimeout --> EndEx
MapCache --> EndEx
MapValid --> EndEx
MapUnknown --> EndEx
```

**Diagram sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Dependency Analysis
- Coupling:
  - AuthRepositoryImpl depends on both AuthRemoteDataSource and AuthLocalDataSource, enabling seamless switching between remote and local access.
  - AuthRemoteDataSourceImpl depends on Dio, NetworkInfo, ApiEndpoints, and AppUtils for error normalization.
  - AuthLocalDataSourceImpl depends on GetStorage and AppConstants for keys.
- Cohesion:
  - Each data source encapsulates a single responsibility: remote HTTP access or local storage.
- External dependencies:
  - Dio for HTTP requests.
  - GetStorage for local persistence.
  - ConnectivityPlus for network connectivity checks.

```mermaid
graph TB
Repo["AuthRepositoryImpl"] --> RDS["AuthRemoteDataSourceImpl"]
Repo --> LDS["AuthLocalDataSourceImpl"]
RDS --> Dio["Dio"]
RDS --> Net["NetworkInfo"]
RDS --> API["ApiEndpoints"]
RDS --> Utils["AppUtils"]
LDS --> GS["GetStorage"]
LDS --> AC["AppConstants"]
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L18)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L23)
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L12)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L7)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L8-L10)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L124)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Performance Considerations
- Network efficiency:
  - Reuse a single Dio instance per environment to benefit from connection pooling.
  - Keep request payloads minimal; only send required fields (as implemented).
- Local caching:
  - Prefer JSON serialization for small payloads; avoid excessive caching of large data.
  - Use separate keys for user and token to minimize read/write overhead.
- Error short-circuit:
  - Perform connectivity checks before network calls to avoid unnecessary retries.
- Memory:
  - Avoid holding large serialized strings in memory; process incrementally if needed.

## Troubleshooting Guide
Common issues and resolutions:
- No internet connection:
  - Symptom: NetworkException during login.
  - Resolution: Ensure device has connectivity; verify NetworkInfo.checkConnection() is invoked before requests.
- Login fails with server error:
  - Symptom: ServerException with HTTP status.
  - Resolution: Inspect response payload; confirm credentials and endpoint correctness.
- Cache not found:
  - Symptom: CacheException when retrieving cached user.
  - Resolution: Verify user was cached after successful login; check AppConstants.userKey value.
- Token not persisted:
  - Symptom: Token appears null after login.
  - Resolution: Confirm UserModel contains token and AuthLocalDataSourceImpl writes tokenKey when token is present.
- Unexpected error mapping:
  - Symptom: UnknownFailure instead of specific failure.
  - Resolution: Ensure exceptions are AppException subclasses; verify AppUtils.exceptionToFailure mapping coverage.

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L44-L64)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L31-L42)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

## Conclusion
The Data Sources implementation cleanly separates remote and local authentication concerns. AuthRemoteDataSource and AuthLocalDataSource define clear contracts, while AuthRepositoryImpl orchestrates operations and normalizes errors into Failures. This design enables easy swapping between remote and local data access, robust error handling, and maintainable code. The use of constants, models, and utilities further improves modularity and testability.