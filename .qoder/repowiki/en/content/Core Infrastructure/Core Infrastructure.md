# Core Infrastructure

<cite>
**Referenced Files in This Document**
- [lib/main.dart](file://lib/main.dart)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)
- [lib/app/routes/app_routes.dart](file://lib/app/routes/app_routes.dart)
- [lib/app/routes/app_pages.dart](file://lib/app/routes/app_pages.dart)
- [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart)
- [lib/app/theme/app_theme.dart](file://lib/app/theme/app_theme.dart)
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
10. [Appendices](#appendices)

## Introduction
This document describes the Core Infrastructure that underpins the entire application. It covers shared utilities, error handling mechanisms, constants management, and network configuration. It also documents the exception and failure hierarchies, error propagation patterns, logging mechanisms, and configuration management. Practical examples illustrate network client configuration, connectivity monitoring, and error handling strategies. Finally, it explains how the core infrastructure supports all architectural layers and maintains consistency across the application.

## Project Structure
The core infrastructure resides under lib/core and is integrated at application startup and throughout the app’s layers. The main entry initializes storage and theme, then launches the routing system. The core modules provide:
- Constants for app metadata, storage keys, pagination defaults, timeouts, and default credentials
- Endpoints for API base URL and resource paths
- Error types and failure abstractions for robust error handling
- Network client built on Dio with interceptors and logging
- Connectivity utilities using connectivity_plus
- Utility functions for converting Dio errors to domain exceptions and failures, plus validation helpers

```mermaid
graph TB
subgraph "Application Startup"
MAIN["lib/main.dart"]
THEME_CTRL["lib/app/theme/theme_controller.dart"]
end
subgraph "Core Infrastructure"
CONST_APP["lib/core/constants/app_constants.dart"]
CONST_API["lib/core/constants/api_endpoints.dart"]
ERR_EXC["lib/core/errors/exceptions.dart"]
ERR_FAIL["lib/core/errors/failures.dart"]
NET_DIO["lib/core/network/dio_client.dart"]
NET_INFO["lib/core/network/network_info.dart"]
UTILS["lib/core/utils/app_utils.dart"]
end
subgraph "Routing & UI"
ROUTES["lib/app/routes/app_routes.dart"]
PAGES["lib/app/routes/app_pages.dart"]
THEME_DEF["lib/app/theme/app_theme.dart"]
end
MAIN --> CONST_APP
MAIN --> CONST_API
MAIN --> THEME_CTRL
MAIN --> PAGES
PAGES --> ROUTES
THEME_CTRL --> CONST_APP
THEME_CTRL --> THEME_DEF
NET_DIO --> CONST_API
NET_DIO --> CONST_APP
NET_DIO --> UTILS
NET_DIO --> ERR_EXC
NET_INFO --> ERR_EXC
UTILS --> ERR_EXC
UTILS --> ERR_FAIL
```

**Diagram sources**
- [lib/main.dart](file://lib/main.dart#L10-L28)
- [lib/app/routes/app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [lib/app/routes/app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)
- [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)
- [lib/app/theme/app_theme.dart](file://lib/app/theme/app_theme.dart#L1-L304)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

**Section sources**
- [lib/main.dart](file://lib/main.dart#L1-L54)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [lib/app/routes/app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [lib/app/routes/app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)
- [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)
- [lib/app/theme/app_theme.dart](file://lib/app/theme/app_theme.dart#L1-L304)
- [pubspec.yaml](file://pubspec.yaml#L30-L58)

## Core Components
- Constants
  - App metadata, storage keys, pagination defaults, timeouts, and default credentials are centralized for consistency.
- API Endpoints
  - Base URL and resource paths are defined in one place to avoid duplication and improve maintainability.
- Error Types and Failures
  - A hierarchy of domain exceptions and failures separates platform/Dio specifics from business logic, enabling predictable error handling.
- Network Client
  - A Dio-based client configures timeouts, headers, and logging, with interceptors for request/response/error handling.
- Connectivity
  - A simple abstraction checks connectivity and throws a dedicated exception when offline.
- Utilities
  - Converts Dio errors to domain exceptions and exceptions to failures, and provides validation helpers.

**Section sources**
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Architecture Overview
The core infrastructure sits beneath all layers and is consumed by presentation and domain layers. The application startup initializes storage and theme, then delegates routing to GetX. The network client centralizes HTTP concerns, while utilities translate errors into domain-safe types. Constants and endpoints ensure consistent configuration across the app.

```mermaid
graph TB
APP["lib/main.dart<br/>Startup & Routing"]
THEME["lib/app/theme/theme_controller.dart<br/>Theme Persistence"]
ROUTES["lib/app/routes/app_routes.dart<br/>Route Names"]
PAGES["lib/app/routes/app_pages.dart<br/>GetX Pages"]
CONST_APP["lib/core/constants/app_constants.dart<br/>App Constants"]
CONST_API["lib/core/constants/api_endpoints.dart<br/>API Endpoints"]
ERR_EXC["lib/core/errors/exceptions.dart<br/>Domain Exceptions"]
ERR_FAIL["lib/core/errors/failures.dart<br/>Domain Failures"]
NET_DIO["lib/core/network/dio_client.dart<br/>HTTP Client"]
NET_INFO["lib/core/network/network_info.dart<br/>Connectivity"]
UTILS["lib/core/utils/app_utils.dart<br/>Error & Validation Utils"]
APP --> CONST_APP
APP --> CONST_API
APP --> THEME
APP --> PAGES
PAGES --> ROUTES
NET_DIO --> CONST_API
NET_DIO --> CONST_APP
NET_DIO --> UTILS
NET_DIO --> ERR_EXC
NET_INFO --> ERR_EXC
UTILS --> ERR_EXC
UTILS --> ERR_FAIL
```

**Diagram sources**
- [lib/main.dart](file://lib/main.dart#L10-L28)
- [lib/app/routes/app_routes.dart](file://lib/app/routes/app_routes.dart#L1-L12)
- [lib/app/routes/app_pages.dart](file://lib/app/routes/app_pages.dart#L1-L43)
- [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Detailed Component Analysis

### Constants Management
- Purpose: Provide a single source of truth for app-wide values.
- Key areas:
  - App info (name)
  - Storage keys (user, theme, token)
  - Pagination defaults (limit, skip)
  - Timeouts (connect/receive)
  - Default credentials for testing
- Impact: Ensures consistency across layers and simplifies configuration changes.

**Section sources**
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

### API Endpoints
- Purpose: Centralize base URL and endpoint paths.
- Includes: Base URL and resource paths for auth, products, posts, users.
- Impact: Reduces duplication and improves maintainability.

**Section sources**
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)

### Error Handling Mechanisms and Hierarchies
- Domain Exceptions
  - Base exception with message, optional status code, and optional error code.
  - Specializations: server, network, cache, unauthorized, not found, timeout, validation.
- Domain Failures
  - Abstraction for failures with message and optional code.
  - Specializations mirror exceptions for failure propagation to UI/business layers.
- Propagation pattern:
  - Convert Dio exceptions to domain exceptions via utilities.
  - Convert domain exceptions to failures for UI/business consumption.
  - Throw or propagate as needed by calling layers.

```mermaid
classDiagram
class AppException {
+String message
+int statusCode
+String errorCode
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
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L86)

**Section sources**
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L86)

### Network Configuration and Client
- Configuration
  - Base URL from endpoints constant
  - Connect/receive timeouts from app constants
  - JSON headers
- Interceptors
  - Request/response/error pass-through
  - Logging interceptor enabled in debug mode
- Methods
  - Convenience wrappers for GET, POST, PUT, DELETE
  - Preserve DioException for upstream handling
- Usage pattern
  - Inject client where HTTP requests are needed
  - Use connectivity guard before requests

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant Client as "DioClient"
participant Dio as "Dio"
participant Interceptors as "Interceptors"
participant Endpoint as "API Endpoint"
Caller->>Client : "GET /path"
Client->>Dio : "get(path)"
Dio->>Interceptors : "onRequest"
Interceptors-->>Dio : "proceed"
Dio->>Endpoint : "HTTP Request"
Endpoint-->>Dio : "HTTP Response"
Dio->>Interceptors : "onResponse"
Interceptors-->>Dio : "proceed"
Dio-->>Client : "Response"
Client-->>Caller : "Response"
```

**Diagram sources**
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L54-L90)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L4)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L17-L18)

**Section sources**
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

### Connectivity Monitoring
- Abstraction
  - NetworkInfo interface exposes isConnected getter and checkConnection method.
- Implementation
  - Uses connectivity_plus to detect connectivity state.
  - Throws a dedicated NetworkException when offline.
- Usage pattern
  - Call checkConnection before network-bound operations to fail fast with a domain error.

```mermaid
flowchart TD
Start(["Call checkConnection"]) --> IsConnected["Check connectivity"]
IsConnected --> Connected{"Connected?"}
Connected --> |Yes| Done["Return"]
Connected --> |No| ThrowErr["Throw NetworkException"]
ThrowErr --> Done
```

**Diagram sources**
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L9-L29)

**Section sources**
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)

### Utility Functions and Error Conversion
- Dio to AppException
  - Maps DioExceptionType and HTTP status codes to domain exceptions.
- AppException to Failure
  - Maps domain exceptions to failures for UI/business layers.
- Validation helpers
  - Email, password, username validation.
- Text utilities
  - Truncation with ellipsis.

```mermaid
flowchart TD
A["DioException"] --> B{"Type?"}
B --> |timeout/send/receive| T["TimeoutException"]
B --> |badResponse| S["Status code mapping"]
B --> |cancel| C["AppException(cancel)"]
B --> |connectionError| N["NetworkException"]
B --> |badCertificate| SSL["AppException(bad certificate)"]
B --> |unknown| U["AppException(unknown)"]
S --> SC{"401/404/5xx?"}
SC --> |401| UN["UnauthorizedException"]
SC --> |404| NF["NotFoundException"]
SC --> |500/502/503| SE["ServerException"]
SC --> |other| OSE["ServerException(status)"]
T --> E["AppException -> Failure"]
N --> E
UN --> E
NF --> E
SE --> E
OSE --> E
C --> E
SSL --> E
U --> E
```

**Diagram sources**
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)

**Section sources**
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

### Logging Mechanisms
- Logging interceptor is attached to the Dio client.
- Enabled for request/response bodies and errors in debug mode.
- Provides visibility into request lifecycle for diagnostics.

**Section sources**
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)

### Configuration Management
- App constants and endpoints are imported and used by the network client and theme controller.
- Theme persistence uses storage keys from constants.
- Startup logic reads stored user data to decide initial route.

**Section sources**
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart#L1-L50)
- [lib/main.dart](file://lib/main.dart#L10-L28)

### Examples of Usage Patterns
- Network client configuration
  - Base URL, timeouts, headers, and logging are configured in the client constructor.
  - Reference: [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L8-L50)
- Connectivity monitoring
  - Guard network calls with a connectivity check before invoking the client.
  - Reference: [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- Error handling strategies
  - Convert Dio errors to domain exceptions and then to failures for UI handling.
  - Reference: [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)

**Section sources**
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L8-L50)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)

## Dependency Analysis
The core infrastructure depends on third-party libraries for HTTP, connectivity, and functional programming. These dependencies are declared in pubspec.yaml and are used by the core components.

```mermaid
graph TB
PUB["pubspec.yaml"]
DIO["dio"]
CONNECTIVITY["connectivity_plus"]
CACHED_IMAGE["cached_network_image"]
SHIMMER["shimmer"]
DARTZ["dartz"]
GET["get"]
GET_STORAGE["get_storage"]
PUB --> DIO
PUB --> CONNECTIVITY
PUB --> CACHED_IMAGE
PUB --> SHIMMER
PUB --> DARTZ
PUB --> GET
PUB --> GET_STORAGE
```

**Diagram sources**
- [pubspec.yaml](file://pubspec.yaml#L30-L58)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L30-L58)

## Performance Considerations
- Timeouts
  - Configure connect and receive timeouts to prevent hanging requests.
  - Reference: [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart#L17-L18)
- Logging overhead
  - Logging interceptor is useful but can increase overhead; keep enabled primarily in debug builds.
  - Reference: [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)
- Validation helpers
  - Use lightweight regex and length checks to avoid expensive validations.
  - Reference: [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L108-L123)

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Network connectivity
  - Use the connectivity guard to detect offline scenarios and throw a NetworkException.
  - Reference: [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- Dio errors
  - Convert DioException to domain exceptions using the conversion utility.
  - Reference: [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)
- Status code mapping
  - Inspect status code branches to ensure proper mapping to UnauthorizedException, NotFoundException, or ServerException.
  - Reference: [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L34-L75)
- Logging
  - Enable logging interceptor during development to capture request/response details.
  - Reference: [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)

**Section sources**
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L34-L75)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)

## Conclusion
The Core Infrastructure establishes a consistent foundation for the application by centralizing configuration, enforcing a clear error model, and providing reliable networking and validation utilities. Its design enables all architectural layers to depend on stable abstractions, simplifying maintenance and ensuring predictable behavior across environments.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices
- Application startup and routing integration
  - Startup initializes storage and theme, then launches GetX routing with pre-defined pages.
  - Reference: [lib/main.dart](file://lib/main.dart#L10-L28), [lib/app/routes/app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- Theme integration
  - ThemeController persists and applies theme mode using storage keys from constants.
  - Reference: [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L28), [lib/app/theme/app_theme.dart](file://lib/app/theme/app_theme.dart#L45-L172)

**Section sources**
- [lib/main.dart](file://lib/main.dart#L10-L28)
- [lib/app/routes/app_pages.dart](file://lib/app/routes/app_pages.dart#L16-L41)
- [lib/app/theme/theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L28)
- [lib/app/theme/app_theme.dart](file://lib/app/theme/app_theme.dart#L45-L172)