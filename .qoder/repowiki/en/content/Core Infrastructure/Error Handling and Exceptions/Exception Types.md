# Exception Types

<cite>
**Referenced Files in This Document**
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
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
This document explains the Exception Types system used in the application. It covers the exception hierarchy, custom exception classes, and their specific use cases. It also clarifies when exceptions are thrown versus when failures are returned, demonstrates exception creation and throwing patterns, and describes exception chaining behavior. Finally, it outlines the relationship between exceptions and the broader error handling strategy, and provides guidelines for creating new exception types and best practices for exception handling.

## Project Structure
The error handling system is organized around two complementary layers:
- Exceptions: Runtime error types used internally and propagated up the call stack.
- Failures: Domain-level error representations used by business logic and UI layers.

These are supported by utilities that convert between exceptions and failures, and by network clients that surface raw errors for conversion.

```mermaid
graph TB
subgraph "Core Errors"
EX["exceptions.dart<br/>AppException + subclasses"]
FL["failures.dart<br/>Failure + subclasses"]
end
AU["app_utils.dart<br/>handleDioError()<br/>exceptionToFailure()"]
DC["dio_client.dart<br/>Dio client wrapper"]
UC["login_usecase.dart<br/>returns Either<Failure, T>"]
AC["auth_controller.dart<br/>renders failure.message"]
DC --> AU
AU --> EX
AU --> FL
UC --> FL
AC --> UC
```

**Diagram sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L124)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L124)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Core Components
- AppException and its subclasses represent runtime errors surfaced by the application. They carry a message, optional HTTP-like status code, and an optional error code.
- Failure and its subclasses represent domain-level errors used by business logic and UI rendering. They carry a message and an optional code.
- AppUtils bridges the gap by converting DioException to AppException and then mapping AppException to Failure.
- The network client (DioClient) surfaces DioException to callers, who then convert them to domain-friendly errors via AppUtils.
- Business logic (use cases) return Either<Failure, T>, enabling functional-style error handling.
- Presentation logic reads failure.message to display user-facing messages.

Key characteristics:
- Exceptions are thrown for exceptional conditions and are intended to propagate up the call stack.
- Failures are returned as part of a functional error model (Either) to avoid throwing across boundaries.
- AppUtils centralizes conversion logic to keep domain code clean and consistent.

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L124)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Architecture Overview
The error handling architecture separates concerns:
- Network layer throws DioException, which is rethrown by the client.
- AppUtils converts DioException to AppException and then to Failure.
- Use cases return Either<Failure, T>.
- Controllers render failure.message to the UI.

```mermaid
sequenceDiagram
participant View as "UI"
participant Ctrl as "AuthController"
participant Use as "LoginUseCase"
participant Repo as "AuthRepository"
participant Net as "DioClient"
participant Util as "AppUtils"
View->>Ctrl : "Submit login"
Ctrl->>Use : "call(username, password)"
Use->>Repo : "login(...)"
Repo->>Net : "HTTP request"
Net-->>Repo : "DioException"
Repo->>Util : "Convert error"
Util-->>Repo : "AppException -> Failure"
Repo-->>Use : "Left(Failure)"
Use-->>Ctrl : "Left(Failure)"
Ctrl->>Ctrl : "Set errorMessage"
Ctrl-->>View : "Display failure.message"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L90)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L9-L99)

## Detailed Component Analysis

### Exception Hierarchy
The exception hierarchy defines typed runtime errors:
- AppException: base exception with message, optional statusCode, and optional errorCode.
- ServerException: server-side errors (e.g., 5xx).
- NetworkException: connectivity or transport errors.
- CacheException: cache-related errors.
- UnauthorizedException: authentication failure (status 401).
- NotFoundException: resource not found (status 404).
- TimeoutException: request timeouts.
- ValidationException: validation errors.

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

### Failure Hierarchy
Failures mirror exceptions at the domain level:
- Failure: base failure with message and optional code.
- ServerFailure, NetworkFailure, CacheFailure, UnauthorizedFailure, NotFoundFailure, TimeoutFailure, ValidationFailure, UnknownFailure.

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

### Conversion Utilities
AppUtils provides:
- handleDioError(DioException): maps DioException to AppException.
- exceptionToFailure(AppException): maps AppException to Failure.

```mermaid
flowchart TD
Start(["DioException"]) --> TypeSwitch["Switch on error.type"]
TypeSwitch --> ConnTimeout["Connection/Read/ Send timeout"]
ConnTimeout --> MakeTO["Create TimeoutException"]
TypeSwitch --> BadResp["badResponse"]
BadResp --> StatusSwitch["Switch on statusCode"]
StatusSwitch --> S400["400 -> AppException(status=400)"]
StatusSwitch --> S401["401 -> UnauthorizedException"]
StatusSwitch --> S404["404 -> NotFoundException"]
StatusSwitch --> S5xx["5xx -> ServerException(status=5xx)"]
StatusSwitch --> Other["Other -> ServerException(statusCode)"]
TypeSwitch --> Cancel["cancel -> AppException('cancelled')"]
TypeSwitch --> ConnErr["connectionError -> NetworkException"]
TypeSwitch --> SSL["badCertificate -> AppException('SSL error')"]
TypeSwitch --> Unknown["unknown -> AppException('something went wrong')"]
MakeTO --> EndEx["Return AppException"]
S400 --> EndEx
S401 --> EndEx
S404 --> EndEx
S5xx --> EndEx
Other --> EndEx
Cancel --> EndEx
ConnErr --> EndEx
SSL --> EndEx
Unknown --> EndEx
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L9-L75)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L124)

### Throwing vs Returning Failures
- Throwing: Exceptions are thrown by the network client when a DioException occurs. The client rethrows the error so higher layers can convert it.
- Returning: Use cases return Either<Failure, T>. The left side carries a Failure, which is rendered by the controller as a user-facing message.

```mermaid
sequenceDiagram
participant Net as "DioClient"
participant Util as "AppUtils"
participant Use as "LoginUseCase"
participant Ctrl as "AuthController"
Net-->>Use : "DioException (rethrown)"
Use->>Util : "Convert to AppException"
Util-->>Use : "AppException"
Use->>Util : "Map to Failure"
Util-->>Use : "Failure"
Use-->>Ctrl : "Left(Failure)"
Ctrl->>Ctrl : "Set errorMessage"
Ctrl-->>Ctrl : "Render message"
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L67-L89)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L90)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)

### Exception Chaining Behavior
- AppException does not chain causes by default; it stores a message and optional metadata (statusCode, errorCode).
- If chaining is desired, wrap the original error in a new AppException while preserving the cause and adding context. This pattern is recommended when surfacing AppException to higher layers.

Guidelines:
- Preserve the underlying cause when appropriate.
- Add contextual message text to aid debugging and user communication.
- Keep statusCode/errorCode consistent with HTTP semantics for compatibility with downstream mapping.

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L14)

### Example Creation and Throwing Patterns
- Creating exceptions:
  - Use constructors of specific subclasses (e.g., UnauthorizedException, NotFoundException) to signal domain-specific errors.
  - For generic server errors, use ServerException with an optional statusCode.
- Throwing exceptions:
  - The network client rethrows DioException to allow upstream conversion.
  - In business logic, throw AppException when encountering exceptional conditions that should not be handled further.
- Converting to failures:
  - Use AppUtils.exceptionToFailure to transform AppException into a Failure for functional error handling.

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L67-L89)

## Dependency Analysis
The error handling system exhibits clear separation of concerns:
- Network layer depends on Dio and produces DioException.
- AppUtils depends on exceptions.dart and failures.dart to translate errors.
- Use cases depend on failures.dart and return Either<Failure, T>.
- Controllers depend on use cases and render failure.message.

```mermaid
graph LR
Dio["Dio"] --> DC["DioClient"]
DC --> AU["AppUtils"]
AU --> EX["AppException"]
AU --> FL["Failure"]
UC["LoginUseCase"] --> FL
AC["AuthController"] --> UC
AC --> FL
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L124)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L124)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Performance Considerations
- Exception allocation: Prefer Failure for frequent, expected error paths to avoid exception overhead.
- Exception throwing: Reserve AppException for truly exceptional conditions to minimize performance impact.
- Conversion cost: AppUtils conversion is lightweight but should still be centralized to avoid duplication.
- Logging: Use interceptors and logging utilities to capture error details without impacting business logic.

## Troubleshooting Guide
Common scenarios and resolutions:
- Network errors: NetworkException indicates connectivity issues; present a retry prompt and check device connectivity.
- Authentication errors: UnauthorizedException suggests session expiry; redirect to login and clear stored tokens.
- Resource not found: NotFoundException indicates missing resources; inform the user and disable related actions.
- Server errors: ServerException with status codes helps route to appropriate UI feedback; log statusCode for diagnostics.
- Timeouts: TimeoutException suggests slow networks; offer retry with extended timeouts or offline mode.
- Validation errors: ValidationException indicates invalid inputs; show field-specific messages.

Best practices:
- Always convert low-level errors to domain-level Failures before returning from repositories/use cases.
- Present user-friendly messages from Failure.message in UI.
- Log underlying causes and metadata (statusCode, errorCode) for debugging.

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)

## Conclusion
The Exception Types system cleanly separates runtime exceptions from domain failures, enabling robust error handling across layers. Exceptions are reserved for exceptional conditions and are converted to Failures for functional error handling and UI rendering. By following the established patterns and guidelines, developers can maintain consistency, improve debuggability, and deliver clear user experiences.