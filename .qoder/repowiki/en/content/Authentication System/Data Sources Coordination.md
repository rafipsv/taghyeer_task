# Data Sources Coordination

<cite>
**Referenced Files in This Document**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [user_model.dart](file://lib/data/models/user_model.dart)
- [user.dart](file://lib/domain/entities/user.dart)
- [network_info.dart](file://lib/core/network/network_info.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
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
This document explains the Authentication Data Sources coordination in the application. It covers:
- Remote data source for API communication (login via HTTP)
- Local data source for persistent storage using GetStorage
- Repository coordination between remote and local sources
- Error handling, caching, offline-first behavior, and storage security considerations

## Project Structure
The authentication data layer follows a clean architecture pattern:
- Domain defines the repository interface
- Data implements the repository and coordinates two data sources:
  - Remote data source for HTTP requests
  - Local data source for persistent storage
- Supporting utilities include network info, constants, models, and error handling

```mermaid
graph TB
subgraph "Domain Layer"
DRepo["AuthRepository (interface)"]
end
subgraph "Data Layer"
RDS["AuthRemoteDataSource (interface)"]
LDS["AuthLocalDataSource (interface)"]
Repo["AuthRepositoryImpl"]
end
subgraph "Infrastructure"
Net["NetworkInfo"]
Dio["Dio HTTP Client"]
GS["GetStorage"]
end
subgraph "Models"
UEnt["User (entity)"]
UMod["UserModel"]
end
subgraph "Errors & Utils"
Ex["Exceptions"]
Fl["Failures"]
AU["AppUtils"]
end
DRepo --> Repo
Repo --> RDS
Repo --> LDS
RDS --> Net
RDS --> Dio
LDS --> GS
UMod --> UEnt
AU --> Ex
AU --> Fl
```

**Diagram sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

**Section sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Core Components
- AuthRemoteDataSource: Defines and implements the login operation using Dio and NetworkInfo.
- AuthLocalDataSource: Defines and implements user caching, retrieval, logout, and session checks using GetStorage.
- AuthRepositoryImpl: Coordinates remote and local sources, handles errors, and exposes a unified interface to the domain.
- Supporting utilities: NetworkInfo for connectivity checks, AppConstants and ApiEndpoints for configuration, UserModel/User entity for data modeling, Exceptions/Failures for error representation, and AppUtils for exception-to-failure conversion.

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L67)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L62)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L84)
- [network_info.dart](file://lib/core/network/network_info.dart#L4-L30)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L125)

## Architecture Overview
The repository acts as a coordinator:
- On login, it delegates to the remote data source, then caches the result locally.
- On subsequent runs, it can fetch the cached user to support offline-first behavior.
- It centralizes error handling by converting exceptions to domain failures.

```mermaid
sequenceDiagram
participant UI as "UI Layer"
participant Repo as "AuthRepositoryImpl"
participant RDS as "AuthRemoteDataSourceImpl"
participant Net as "NetworkInfo"
participant Dio as "Dio"
participant LDS as "AuthLocalDataSourceImpl"
participant GS as "GetStorage"
UI->>Repo : "login(username, password)"
Repo->>RDS : "login()"
RDS->>Net : "checkConnection()"
Net-->>RDS : "connected?"
RDS->>Dio : "POST /auth/login"
Dio-->>RDS : "HTTP 200 + JSON"
RDS-->>Repo : "UserModel"
Repo->>LDS : "cacheUser(UserModel)"
LDS->>GS : "write user_key, token_key"
LDS-->>Repo : "void"
Repo-->>UI : "Right(User)"
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L18-L34)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)

## Detailed Component Analysis

### AuthRemoteDataSource Implementation
Responsibilities:
- Enforce network connectivity prior to API calls
- Perform HTTP POST to the login endpoint with JSON payload
- Parse successful responses into UserModel
- Convert Dio exceptions and generic errors into domain-appropriate exceptions

Key behaviors:
- Network check via NetworkInfo before sending request
- Status code validation; throws ServerException on non-200 responses
- Specific handling for connection timeouts, connection errors, and bad responses
- Uses ApiEndpoints.baseUrl and ApiEndpoints.login for URL construction

Error handling highlights:
- Connection errors and timeouts mapped to NetworkException
- HTTP error responses mapped to ServerException with status code
- Generic catch-all wraps errors in ServerException

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L67)
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L29)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L7)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L41)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)

### AuthLocalDataSource Implementation
Responsibilities:
- Persist user data and auth token to GetStorage
- Retrieve cached user data and token
- Clear cached user and token on logout
- Indicate logged-in state based on presence of cached user

Key behaviors:
- Reads/writes AppConstants.userKey and AppConstants.tokenKey
- Encodes/decodes JSON for UserModel persistence
- Throws CacheException when no cached user is present
- Returns null-safe token retrieval

Security considerations:
- Token stored in secure local storage via GetStorage
- Sensitive fields are part of the persisted UserModel

**Section sources**
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L62)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L8-L10)
- [user_model.dart](file://lib/data/models/user_model.dart#L30-L42)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L34-L41)

### Repository Coordination Mechanism
Responsibilities:
- Expose domain-friendly methods: login, getCachedUser, cacheUser, logout, isLoggedIn
- Coordinate remote and local sources
- Centralize error handling and convert to domain failures

Processing logic:
- Login: remote login -> cache result -> return success
- getCachedUser: read from local storage -> return success or failure
- cacheUser: persist user entity to local storage
- logout: clear cached user and token
- isLoggedIn: check presence of cached user

Integration patterns:
- Entity-to-model conversion using UserModel.fromEntity
- Unified Either<Failure, T> return type for all operations
- AppUtils.exceptionToFailure for consistent error mapping

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L84)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)
- [user_model.dart](file://lib/data/models/user_model.dart#L44-L56)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### Data Models and Entities
- User (domain): immutable entity with identity and optional tokens
- UserModel (data): extends User, adds serialization and factory constructors
- Mapping: UserModel.fromEntity enables repository operations to persist domain entities

```mermaid
classDiagram
class User {
+int id
+string username
+string email
+string firstName
+string lastName
+string gender
+string image
+string? token
+string? refreshToken
+fullName() string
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
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L58)

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L58)

### Error Handling and Failure Mapping
- AppException hierarchy encapsulates all backend/frontend errors
- AppUtils converts Dio exceptions to AppException variants
- AppUtils.exceptionToFailure maps AppException to domain Failure subclasses
- AuthRepositoryImpl catches AppException and returns Left(Failure)

```mermaid
flowchart TD
Start(["Exception Thrown"]) --> TypeCheck{"Is it DioException?"}
TypeCheck --> |Yes| DioType["Switch on DioExceptionType"]
DioType --> ConnTimeout["Connection/Timeout -> TimeoutException"]
DioType --> BadResp["BadResponse -> _handleResponseError(status)"]
DioType --> ConnError["ConnectionError -> NetworkException"]
DioType --> OtherDio["Other -> AppException"]
TypeCheck --> |No| IsAppEx{"Is AppException?"}
IsAppEx --> |Yes| MapEx["exceptionToFailure()"]
IsAppEx --> |No| Unknown["Wrap as UnknownFailure"]
BadResp --> MapEx
ConnTimeout --> MapEx
ConnError --> MapEx
OtherDio --> MapEx
MapEx --> End(["Failure returned"])
Unknown --> End
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L29-L33)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L29-L33)

## Dependency Analysis
- AuthRepositoryImpl depends on both AuthRemoteDataSource and AuthLocalDataSource
- AuthRemoteDataSource depends on Dio, NetworkInfo, and ApiEndpoints
- AuthLocalDataSource depends on GetStorage and AppConstants
- Models depend on entities; repository uses both for persistence and mapping

```mermaid
graph LR
Repo["AuthRepositoryImpl"] --> RDS["AuthRemoteDataSourceImpl"]
Repo --> LDS["AuthLocalDataSourceImpl"]
RDS --> Net["NetworkInfoImpl"]
RDS --> Dio["Dio"]
RDS --> AE["ApiEndpoints"]
LDS --> GS["GetStorage"]
LDS --> AC["AppConstants"]
Repo --> UM["UserModel"]
UM --> UE["User"]
AU["AppUtils"] --> EX["Exceptions"]
AU --> FL["Failures"]
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L18)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L23)
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L12)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L7)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L8-L10)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L18)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L23)
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L12)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L7)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L8-L10)
- [user_model.dart](file://lib/data/models/user_model.dart#L3-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

## Performance Considerations
- Network checks before requests reduce unnecessary retries and improve UX
- Local caching avoids redundant network calls and supports offline-first behavior
- JSON encoding/decoding is O(n) per user object; keep payloads minimal
- Consider pagination and lazy loading for larger datasets if extended beyond authentication

## Troubleshooting Guide
Common scenarios and resolutions:
- No internet connection: NetworkInfo.checkConnection triggers NetworkException; UI should prompt retry or show offline mode
- Login fails with non-200: ServerException with status code; repository maps to ServerFailure
- Cache miss: CacheException indicates no cached user; fallback to remote login
- Session expired: UnauthorizedException mapped to UnauthorizedFailure; trigger re-authentication flow
- Timeout or SSL errors: TimeoutException/NetworkException mapped to TimeoutFailure/NetworkFailure; suggest checking connectivity or certificates

Operational tips:
- Verify AppConstants keys match GetStorage entries
- Ensure ApiEndpoints.baseUrl and login path are correct
- Confirm UserModel serialization aligns with server response shape

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L43-L64)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L32-L33)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L34-L99)
- [failures.dart](file://lib/core/errors/failures.dart#L14-L98)

## Conclusion
The authentication data sources coordinate seamlessly:
- Remote data source handles secure, network-backed login with robust error handling
- Local data source persists user and token for offline-first experiences
- Repository orchestrates both, ensuring consistent error mapping and a clean domain interface
- Security is addressed through secure local storage and explicit token handling
- Extending this pattern supports scalable caching, synchronization, and conflict resolution strategies