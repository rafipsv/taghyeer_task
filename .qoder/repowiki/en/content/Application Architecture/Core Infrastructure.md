# Core Infrastructure

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [network_info.dart](file://lib/core/network/network_info.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [pubspec.yaml](file://pubspec.yaml)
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
This document describes the Core Infrastructure layer that provides foundational services and utilities for the entire application. It covers constant definitions, error handling mechanisms, network configuration, and utility functions that are reused across all other layers. The core layer remains independent from application-specific concerns while offering shared configurations, error types, network interceptors, and common utilities.

## Project Structure
The Core Infrastructure resides under lib/core and is composed of:
- Constants: centralized endpoint URLs and application-wide constants
- Errors: exception hierarchy and failure abstractions
- Network: HTTP client wrapper and network connectivity utilities
- Utils: cross-cutting utilities for error translation and validation

```mermaid
graph TB
subgraph "Core"
C1["constants/<br/>api_endpoints.dart"]
C2["constants/<br/>app_constants.dart"]
E1["errors/<br/>exceptions.dart"]
E2["errors/<br/>failures.dart"]
N1["network/<br/>dio_client.dart"]
N2["network/<br/>network_info.dart"]
U1["utils/<br/>app_utils.dart"]
end
subgraph "App Integration"
M["main.dart"]
B["app/bindings/<br/>initial_binding.dart"]
D1["data/datasources/<br/>auth_remote_datasource.dart"]
R1["data/repositories/<br/>auth_repository_impl.dart"]
UC["domain/usecases/<br/>login_usecase.dart"]
end
M --> B
B --> N1
B --> N2
B --> C2
B --> C1
D1 --> N1
D1 --> N2
D1 --> C1
D1 --> E1
R1 --> D1
R1 --> U1
R1 --> E1
R1 --> E2
UC --> R1
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

**Section sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)

## Core Components
- Constants
  - API endpoints centralize base URL and endpoint paths for HTTP requests.
  - Application constants define timeouts, pagination defaults, and storage keys.
- Errors
  - Exception hierarchy models runtime errors with structured metadata.
  - Failure abstractions represent recoverable domain outcomes.
- Network
  - HTTP client wrapper configures base options, interceptors, and convenience methods.
  - Network info checks connectivity and throws appropriate exceptions.
- Utilities
  - Error translation utilities convert low-level exceptions to domain-safe failures.
  - Validation helpers provide reusable input sanitization.

**Section sources**
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Architecture Overview
The Core Infrastructure sits beneath all other layers and is wired via dependency injection. The application initializes storage and theme, then binds core services (HTTP client, network info, storage, connectivity) for downstream layers to consume.

```mermaid
sequenceDiagram
participant App as "MyApp"
participant DI as "InitialBinding"
participant Storage as "GetStorage"
participant Net as "NetworkInfoImpl"
participant HTTP as "DioClient"
participant Repo as "AuthRepositoryImpl"
App->>DI : "Initialize dependencies"
DI->>Storage : "lazyPut GetStorage()"
DI->>Net : "lazyPut NetworkInfoImpl(connectivity)"
DI->>HTTP : "lazyPut DioClient()"
App->>Repo : "Resolve repository via DI"
Note over App,Repo : "Core services injected and ready"
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [initial_binding.dart](file://lib/app/bindings/initial_binding.dart#L26-L82)
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L30)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L52)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L16)

## Detailed Component Analysis

### Constants
- API endpoints
  - Centralized base URL and endpoint paths enable consistent routing across the app.
- Application constants
  - Define timeouts, pagination defaults, and storage keys for tokens, user data, and theme preferences.

Implementation highlights:
- Endpoint class exposes compile-time constants for type safety.
- App constants encapsulate numeric durations and default credentials for testing.

**Section sources**
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

### Error Handling Mechanisms
- Exception hierarchy
  - Provides typed exceptions with message, status code, and error code for precise error signaling.
- Failure abstractions
  - Domain-friendly failures carry message and code for UI and logging.
- Translation utilities
  - Converts low-level exceptions to domain-safe failures for consumption by higher layers.

```mermaid
classDiagram
class AppException {
+String message
+int? statusCode
+String? errorCode
+toString()
}
class ServerException
class NetworkException
class CacheException
class UnauthorizedException
class NotFoundException
class TimeoutException
class ValidationException
AppException <|-- ServerException
AppException <|-- NetworkException
AppException <|-- CacheException
AppException <|-- UnauthorizedException
AppException <|-- NotFoundException
AppException <|-- TimeoutException
AppException <|-- ValidationException
```

**Diagram sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

```mermaid
classDiagram
class Failure {
+String message
+String? code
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
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### Network Configuration and Interceptors
- HTTP client wrapper
  - Configures base options including base URL, timeouts, and headers.
  - Adds request/response/error interceptors for logging and future auth token injection.
  - Exposes convenience methods for GET, POST, PUT, DELETE with DioException propagation.
- Network info
  - Abstracts connectivity checks and throws a NetworkException when offline.

```mermaid
sequenceDiagram
participant DS as "AuthRemoteDataSourceImpl"
participant NI as "NetworkInfoImpl"
participant DC as "DioClient"
participant EX as "Exceptions"
participant UF as "AppUtils"
DS->>NI : "checkConnection()"
NI-->>DS : "Future<void>"
DS->>DC : "post(login endpoint, body)"
DC-->>DS : "Response or DioException"
alt "DioException"
DS->>UF : "handleDioError(error)"
UF-->>DS : "AppException"
DS-->>EX : "rethrow AppException"
else "Success"
DS-->>DS : "parse response"
end
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L130)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)

### Utility Functions
- Error translation
  - Maps DioException types and HTTP status codes to domain AppException variants.
- Domain conversion
  - Translates AppException to Failure for use in repositories and use cases.
- Text and validation helpers
  - Truncation, email, password, and username validators.

```mermaid
flowchart TD
Start(["DioException received"]) --> TypeCheck["Check error.type"]
TypeCheck --> T1{"Timeout?"}
T1 --> |Yes| E1["Return TimeoutException"]
T1 --> |No| T2{"Bad response?"}
T2 --> |Yes| S1["Check status code"]
S1 --> S2{"Known status?"}
S2 --> |401| E2["Return UnauthorizedException"]
S2 --> |404| E3["Return NotFoundException"]
S2 --> |500/502/503| E4["Return ServerException"]
S2 --> |Other| E5["Return ServerException with code"]
T2 --> |No| T3{"Connection error?"}
T3 --> |Yes| E6["Return NetworkException"]
T3 --> |No| E7["Return AppException unknown"]
E1 --> End(["AppException"])
E2 --> End
E3 --> End
E4 --> End
E5 --> End
E6 --> End
E7 --> End
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L75)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

### Repository Integration Pattern
Repositories translate domain exceptions into failures using AppUtils, ensuring UI and domain layers remain decoupled from low-level errors.

```mermaid
sequenceDiagram
participant UC as "LoginUseCase"
participant REPO as "AuthRepositoryImpl"
participant DS as "AuthRemoteDataSourceImpl"
participant UTIL as "AppUtils"
participant FAIL as "Failure"
UC->>REPO : "login(username,password)"
REPO->>DS : "login(...)"
DS-->>REPO : "User or AppException"
alt "AppException"
REPO->>UTIL : "exceptionToFailure(exception)"
UTIL-->>REPO : "Failure"
REPO-->>UC : "Left(Failure)"
else "User"
REPO-->>UC : "Right(User)"
end
```

**Diagram sources**
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L6-L17)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

## Dependency Analysis
The core layer depends on third-party libraries for HTTP, connectivity, and functional programming. These dependencies are declared at the package level and consumed by core services.

```mermaid
graph LR
P["pubspec.yaml"]
DIO["dio"]
CONN["connectivity_plus"]
DARTZ["dartz"]
GS["get_storage"]
P --> DIO
P --> CONN
P --> DARTZ
P --> GS
DC["core/network/dio_client.dart"] --> DIO
NI["core/network/network_info.dart"] --> CONN
AR["data/repositories/auth_repository_impl.dart"] --> DARTZ
AU["core/utils/app_utils.dart"] --> DIO
```

**Diagram sources**
- [pubspec.yaml](file://pubspec.yaml#L30-L58)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L1)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L1)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L9)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L3)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L30-L58)

## Performance Considerations
- HTTP timeouts
  - Connect and receive timeouts are configured centrally and applied consistently across all requests.
- Logging overhead
  - Debug-mode logging interceptor is attached in the HTTP client; consider disabling in production builds to reduce overhead.
- Connectivity checks
  - NetworkInfoImpl performs lightweight connectivity checks; cache results at the call site if frequent checks occur.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common scenarios and patterns:
- Network errors
  - Use NetworkInfoImpl.checkConnection() before making requests to surface NetworkException early.
- HTTP errors
  - Catch DioException in remote datasources and convert to AppException; rely on AppUtils.handleDioError for standardized mapping.
- Repository failures
  - Repositories catch AppException and convert to Failure via AppUtils.exceptionToFailure for UI handling.

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L51-L65)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L29-L33)

## Conclusion
The Core Infrastructure layer provides a robust, reusable foundation for the application. It defines shared constants, a unified error model, a configurable HTTP client with interceptors, and practical utilities. By keeping application-specific logic out of the core, the layer remains independent and maintainable while enabling consistent behavior across all other layers.