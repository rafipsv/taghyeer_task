# Utility Functions

<cite>
**Referenced Files in This Document**
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [main.dart](file://lib/main.dart)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart)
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
This document describes the Utility Functions library used in the application. It focuses on helper functions, validation utilities, error conversion helpers, and text formatting utilities. It also provides guidelines for extending the utility library and maintaining code quality standards, along with performance considerations and best practices.

## Project Structure
The utility functions are primarily located under the core utilities module. Supporting error and failure types, constants, and network client are integrated to provide a cohesive utility ecosystem.

```mermaid
graph TB
subgraph "Core Utilities"
AU["AppUtils<br/>lib/core/utils/app_utils.dart"]
end
subgraph "Errors and Failures"
EX["AppException hierarchy<br/>lib/core/errors/exceptions.dart"]
FL["Failure hierarchy<br/>lib/core/errors/failures.dart"]
end
subgraph "Constants"
AC["AppConstants<br/>lib/core/constants/app_constants.dart"]
end
subgraph "Network"
DC["DioClient<br/>lib/core/network/dio_client.dart"]
end
subgraph "App Entry"
MAIN["main.dart<br/>lib/main.dart"]
end
AU --> EX
AU --> FL
DC --> AC
MAIN --> AC
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [main.dart](file://lib/main.dart#L1-L54)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [main.dart](file://lib/main.dart#L1-L54)

## Core Components
This section documents the primary utility functions and classes available in the library.

- AppUtils
  - Purpose: Centralized helper for error handling, validation, and text formatting.
  - Key capabilities:
    - Convert DioException to AppException
    - Convert AppException to Failure
    - Truncate text with ellipsis
    - Validate email format
    - Validate password length
    - Validate username length

- AppException and Failure hierarchies
  - Purpose: Unified error representation and failure abstraction for consistent error handling across the app.
  - Types include: NetworkException, ServerException, UnauthorizedException, NotFoundException, TimeoutException, CacheException, ValidationException, and their Failure counterparts.

- AppConstants
  - Purpose: Centralized constants for app metadata, storage keys, pagination defaults, timeouts, and default credentials.

- DioClient
  - Purpose: HTTP client wrapper around Dio with shared base options and interceptors, including logging in debug mode.

- Login Screen Integration
  - Purpose: Demonstrates usage of error messaging and UI feedback for validation and authentication flows.

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L124)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L100-L132)

## Architecture Overview
The utility library sits at the core of the application, bridging HTTP requests, error handling, and UI feedback. The flow below illustrates how a network error is normalized into a domain-level exception and then mapped to a failure for UI consumption.

```mermaid
sequenceDiagram
participant UI as "UI Layer"
participant DC as "DioClient"
participant AU as "AppUtils"
participant EX as "AppException"
participant FL as "Failure"
UI->>DC : "Perform HTTP request"
DC-->>UI : "DioException"
UI->>AU : "handleDioError(DioException)"
AU-->>EX : "Create AppException"
UI->>AU : "exceptionToFailure(AppException)"
AU-->>FL : "Map to Failure"
UI-->>UI : "Render error message"
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Detailed Component Analysis

### AppUtils
AppUtils is a static utility class providing:
- Error normalization from DioException to AppException
- Mapping from AppException to Failure for UI handling
- Text truncation with ellipsis
- Validation helpers for email, password, and username

```mermaid
classDiagram
class AppUtils {
+handleDioError(error) AppException
+exceptionToFailure(exception) Failure
+truncateText(text, maxLength) String
+isValidEmail(email) bool
+isValidPassword(password) bool
+isValidUsername(username) bool
}
class AppException {
+String message
+int statusCode
+String errorCode
}
class Failure {
+String message
+String code
}
AppUtils --> AppException : "creates"
AppUtils --> Failure : "maps to"
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L5-L124)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L124)

### Error and Failure Hierarchies
The error and failure hierarchies provide a structured way to represent and propagate errors across layers.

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

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

```mermaid
classDiagram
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
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

### Constants
AppConstants centralizes configuration values used across the app, including storage keys, pagination defaults, timeouts, and default credentials.

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

### Network Client
DioClient encapsulates HTTP configuration and interceptors, ensuring consistent behavior across requests and enabling centralized logging in debug builds.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)

### UI Integration Example
The login screen demonstrates rendering error messages returned from the controller, showcasing how failures and exceptions are surfaced to users.

**Section sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L100-L132)

## Dependency Analysis
The following diagram shows how the utility functions depend on error and failure types, and how the network client integrates with constants.

```mermaid
graph TB
AU["AppUtils"]
EX["AppException"]
FL["Failure"]
DC["DioClient"]
AC["AppConstants"]
AU --> EX
AU --> FL
DC --> AC
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

## Performance Considerations
- Regex validation: Email validation uses a lightweight regular expression. While fast, consider caching compiled patterns if used extensively.
- String operations: Text truncation is O(n) in substring extraction; keep max lengths reasonable to avoid large intermediate strings.
- Error mapping: The exception-to-failure mapping is O(1) branching; ensure minimal allocations inside hot paths.
- HTTP client: Logging interceptor is enabled in debug mode; disable or reduce verbosity in production to minimize overhead.
- Constants: Using constants avoids repeated string allocations and improves readability and maintainability.

## Troubleshooting Guide
Common issues and resolutions:
- Unexpected error types: Verify that DioException types are handled in the error normalization method and that default cases return a safe fallback.
- UI not displaying errors: Ensure the controller sets the error message and the UI observes state changes.
- Validation failures: Confirm that input strings meet minimum length requirements and that trimming is applied for usernames.

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L100-L132)

## Conclusion
The Utility Functions library provides a focused set of helpers for error normalization, validation, and text formatting, integrated with robust error and failure types and centralized constants. By following the guidelines and best practices outlined above, developers can extend the utility library safely and consistently while maintaining performance and readability.