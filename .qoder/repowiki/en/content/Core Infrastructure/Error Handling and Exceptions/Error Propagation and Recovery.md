# Error Propagation and Recovery

<cite>
**Referenced Files in This Document**
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [network_info.dart](file://lib/core/network/network_info.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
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
This document explains how errors propagate and are recovered across the layers of the application, from the data layer (network and local storage) up to the presentation layer (controllers and UI). It focuses on:
- Error types and classification
- Propagation patterns from data sources to use cases and controllers
- Recovery strategies, fallbacks, and graceful degradation
- Reactive state management integration for error display
- Logging, error reporting, and debugging approaches
- Patterns for handling cascading failures and implementing retry mechanisms

## Project Structure
The application follows a layered architecture:
- Presentation: Controllers manage UI state and react to use case outcomes.
- Domain: Use cases orchestrate business logic and return Either<Failure, T>.
- Data: Repositories encapsulate data access and convert exceptions to failures.
- Core: Shared error types, network info, and HTTP client.

```mermaid
graph TB
subgraph "Presentation"
AC["AuthController"]
PC["PostController"]
end
subgraph "Domain"
LUC["LoginUseCase"]
GPSUC["GetPostsUseCase"]
end
subgraph "Data"
AR["AuthRepositoryImpl"]
PR["PostRepositoryImpl"]
ARDS["AuthRemoteDataSourceImpl"]
PRDS["PostRemoteDataSourceImpl"]
end
subgraph "Core"
NI["NetworkInfoImpl"]
DC["DioClient"]
EX["AppException hierarchy"]
FL["Failure hierarchy"]
AU["AppUtils"]
end
AC --> LUC --> AR --> ARDS --> DC
PC --> GPSUC --> PR --> PRDS --> DC
ARDS --> NI
PRDS --> NI
AR --> AU
PR --> AU
DC --> EX
ARDS --> EX
PRDS --> EX
AR --> FL
PR --> FL
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Core Components
- Error model: AppException and Failure define typed error categories for network, server, cache, unauthorized, not found, timeout, validation, and unknown conditions.
- NetworkInfo: Enforces connectivity checks and throws NetworkException when offline.
- DioClient: Provides HTTP operations and logs requests/responses; propagates DioException unchanged.
- Data sources: Remote data sources enforce connectivity, map Dio errors to AppException, and parse responses.
- Repositories: Wrap remote/local calls in try/catch, convert AppException to Failure via AppUtils, and return UnknownFailure otherwise.
- Use cases: Expose Either<Failure, T> to controllers.
- Controllers: Observe Either outcomes, update loading/error state, and expose retry actions.

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)

## Architecture Overview
The error lifecycle moves from network to domain to presentation:

```mermaid
sequenceDiagram
participant UI as "UI"
participant AC as "AuthController"
participant LUC as "LoginUseCase"
participant AR as "AuthRepositoryImpl"
participant ARDS as "AuthRemoteDataSourceImpl"
participant DC as "DioClient"
participant NI as "NetworkInfoImpl"
UI->>AC : "login()"
AC->>LUC : "call(username,password)"
LUC->>AR : "login(...)"
AR->>ARDS : "login(...)"
ARDS->>NI : "checkConnection()"
NI-->>ARDS : "throws NetworkException or ok"
ARDS->>DC : "POST /login"
DC-->>ARDS : "DioException or Response"
ARDS-->>AR : "throws AppException or UserModel"
AR-->>LUC : "Left(Failure) or Right(User)"
LUC-->>AC : "Either<Failure,User>"
AC->>AC : "fold(update state)"
AC-->>UI : "show error or navigate"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L18-L34)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L72-L90)

## Detailed Component Analysis

### Error Types and Classification
- AppException: Base for network, server, cache, unauthorized, not found, timeout, and validation errors. Includes message, optional statusCode, and errorCode.
- Failure: Domain-side representation of errors for use cases and controllers. UnknownFailure covers unhandled cases.

```mermaid
classDiagram
class AppException {
+String message
+int statusCode
+String errorCode
+toString()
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
+String code
+toString()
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
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

### Network Layer and Connectivity Checks
- NetworkInfoImpl checks connectivity and throws NetworkException when offline.
- AuthRemoteDataSourceImpl and PostRemoteDataSourceImpl call NetworkInfo.checkConnection() before HTTP calls.
- On DioException, map connection errors to NetworkException; otherwise map to ServerException with status/message.
- DioClient wraps HTTP calls and rethrows DioException; also logs requests/responses in debug mode.

```mermaid
flowchart TD
Start(["HTTP Request"]) --> CheckConn["Check Connectivity"]
CheckConn --> ConnOK{"Connected?"}
ConnOK --> |No| ThrowNet["Throw NetworkException"]
ConnOK --> |Yes| MakeCall["Dio HTTP Call"]
MakeCall --> DioErr{"DioException?"}
DioErr --> |Yes| MapDio["Map to NetworkException or ServerException"]
DioErr --> |No| ParseResp["Parse Response"]
ParseResp --> RespOK{"Status OK?"}
RespOK --> |Yes| ReturnData["Return Model(s)"]
RespOK --> |No| ThrowServer["Throw ServerException"]
MapDio --> End(["Error Returned"])
ThrowNet --> End
ThrowServer --> End
ReturnData --> End
```

**Diagram sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L14-L28)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L25-L65)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L26-L92)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L90)

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)

### Repository Layer: Exception to Failure Conversion
- Repositories wrap remote calls in try/catch.
- Catch AppException and convert to Failure via AppUtils.exceptionToFailure.
- Catch all others and return UnknownFailure with message.
- Repositories return Either<Failure, T> to use cases.

```mermaid
flowchart TD
RepoStart(["Repository Method"]) --> TryCall["Try Remote Call"]
TryCall --> Success{"Success?"}
Success --> |Yes| ReturnRight["Return Right(result)"]
Success --> |No| IsAppEx{"Is AppException?"}
IsAppEx --> |Yes| ToFailure["Convert via AppUtils.exceptionToFailure"]
IsAppEx --> |No| Unknown["Create UnknownFailure"]
ToFailure --> ReturnLeft["Return Left(Failure)"]
Unknown --> ReturnLeft
ReturnRight --> RepoEnd(["Done"])
ReturnLeft --> RepoEnd
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L22-L34)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L18-L30)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)

### Use Cases: Returning Either<Failure, T>
- Use cases delegate to repositories and return Either unchanged to controllers.
- This preserves typed error information for UI handling.

**Section sources**
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)

### Presentation Layer: Reactive State and Error Handling
- Controllers maintain observable state for loading, error messages, and data.
- Use fold to handle Either<Failure, T>: on left, set error message and stop loading; on right, update data and navigation.
- Provide retry actions to reattempt failed operations.

```mermaid
sequenceDiagram
participant UI as "UI"
participant PC as "PostController"
participant GPSUC as "GetPostsUseCase"
participant PR as "PostRepositoryImpl"
participant PRDS as "PostRemoteDataSourceImpl"
UI->>PC : "loadPosts()"
PC->>GPSUC : "call(limit,skip)"
GPSUC->>PR : "getPosts(...)"
PR->>PRDS : "getPosts(...)"
PRDS-->>PR : "Either<Failure,List<Post>>"
PR-->>GPSUC : "Either<Failure,List<Post>>"
GPSUC-->>PC : "Either<Failure,List<Post>>"
PC->>PC : "fold(set error or update posts)"
PC-->>UI : "render with data or error"
UI->>PC : "retry()"
PC->>PC : "loadPosts() or loadMorePosts()"
```

**Diagram sources**
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L32-L55)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L11-L16)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L14-L30)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L22-L61)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)

### Error Recovery Strategies and Graceful Degradation
- Offline-first behavior: NetworkInfo.checkConnection() throws NetworkException early, preventing unnecessary HTTP calls.
- Typed failures enable targeted UI feedback (e.g., unauthorized vs. not found).
- Fallbacks:
  - getCachedUser in AuthRepositoryImpl provides a read-through cache fallback.
  - Controllers show error messages and disable destructive actions until retry succeeds.
- Graceful degradation:
  - Empty lists with error messages instead of crashing.
  - Pagination continues to work; loadMorePosts() updates hasMore based on received length.

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L36-L46)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L57-L79)

### Retry Mechanisms and Cascading Failure Prevention
- Controllers expose retry() to re-execute failed operations.
- Use cases and repositories preserve Either semantics, allowing controllers to decide whether to retry immediately or defer.
- Recommendations:
  - Introduce exponential backoff and jitter at the repository or data source level.
  - Limit total retries and surface a “max retries reached” Failure to the UI.
  - Debounce rapid retry taps to avoid cascading failures.

**Section sources**
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L86-L92)

## Dependency Analysis
- Controllers depend on use cases; use cases depend on repositories; repositories depend on data sources and AppUtils.
- Data sources depend on DioClient and NetworkInfo.
- AppException and Failure form the contract across layers.

```mermaid
graph LR
AC["AuthController"] --> LUC["LoginUseCase"]
PC["PostController"] --> GPSUC["GetPostsUseCase"]
LUC --> AR["AuthRepositoryImpl"]
GPSUC --> PR["PostRepositoryImpl"]
AR --> ARDS["AuthRemoteDataSourceImpl"]
PR --> PRDS["PostRemoteDataSourceImpl"]
ARDS --> DC["DioClient"]
PRDS --> DC
ARDS --> NI["NetworkInfoImpl"]
PRDS --> NI
AR --> AU["AppUtils"]
PR --> AU
DC --> EX["AppException"]
AR --> FL["Failure"]
PR --> FL
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L94)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Performance Considerations
- Minimize repeated retries by debouncing user actions and enforcing backoff.
- Prefer caching (e.g., getCachedUser) to reduce network-bound failures.
- Keep error messages concise to avoid layout thrashing during frequent updates.
- Use pagination and incremental loading to avoid large payloads that increase failure risk.

## Troubleshooting Guide
- Logging and debugging:
  - DioClient enables request/response logging in debug mode, aiding inspection of payloads and statuses.
  - NetworkException indicates connectivity issues; verify device connectivity and proxy/firewall settings.
  - ServerException carries status codes/messages; inspect response bodies for actionable details.
- Error reporting:
  - Convert all platform/network exceptions to AppException/Failure for consistent handling.
  - Surface UnknownFailure for unexpected errors; log stack traces at the boundary (e.g., repository) for diagnostics.
- UI feedback:
  - Use errorMessage observable to display localized messages.
  - Disable retry until previous operation completes to prevent concurrent failures.
- Recovery:
  - For unauthorized failures, route to login; for not found, show contextual messaging.
  - For timeouts, suggest retry with reduced limits or offline mode.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L46-L64)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L42-L60)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L43-L78)

## Conclusion
The application implements a robust, layered error strategy:
- Clear separation between AppException (low-level) and Failure (domain-level).
- Early connectivity checks and explicit exception-to-failure conversion.
- Reactive controllers that render Either outcomes and support retry.
- Logging and diagnostics integrated at the HTTP client layer.
Adopting retry with backoff, limiting retries, and surfacing actionable messages will further strengthen resilience and user experience.