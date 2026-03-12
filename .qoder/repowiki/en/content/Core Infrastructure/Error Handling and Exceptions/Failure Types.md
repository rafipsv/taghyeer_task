# Failure Types

<cite>
**Referenced Files in This Document**
- [failures.dart](file://lib/core/errors/failures.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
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
This document explains the Failure Types system used throughout the application. It covers the base Failure class and all concrete failure types: ServerFailure, NetworkFailure, CacheFailure, UnauthorizedFailure, NotFoundFailure, TimeoutFailure, ValidationFailure, and UnknownFailure. It describes their purpose, usage patterns, inheritance hierarchy, and how they integrate with the Dartz Either type for functional error handling. It also provides guidance on selecting the right failure type and extending the system with custom failure types.

## Project Structure
The Failure Types system spans several layers:
- Core error model: Failure and concrete failure types
- Domain exceptions and failures: AppException and concrete exception types
- Utilities: conversion helpers from exceptions to failures
- Data layer: repositories wrap exceptions into failures and expose Either<Failure, T>
- Domain layer: use cases return Either<Failure, T>
- Presentation layer: controllers and screens consume Either and display messages

```mermaid
graph TB
subgraph "Core"
F["Failure (abstract)"]
SF["ServerFailure"]
NF["NetworkFailure"]
CF["CacheFailure"]
UF["UnauthorizedFailure"]
NFF["NotFoundFailure"]
TofF["TimeoutFailure"]
VF["ValidationFailure"]
UFz["UnknownFailure"]
end
subgraph "Domain Exceptions"
AE["AppException (abstract)"]
SE["ServerException"]
NE["NetworkException"]
CE["CacheException"]
UE["UnauthorizedException"]
NFE["NotFoundException"]
TE["TimeoutException"]
VE["ValidationException"]
end
subgraph "Utilities"
AU["AppUtils"]
end
subgraph "Data Layer"
AR["AuthRepositoryImpl"]
end
subgraph "Domain Layer"
LU["LoginUseCase"]
end
subgraph "Presentation"
AC["AuthController"]
LS["LoginScreen"]
end
F --> SF
F --> NF
F --> CF
F --> UF
F --> NFF
F --> TofF
F --> VF
F --> UFz
AE --> SE
AE --> NE
AE --> CE
AE --> UE
AE --> NFE
AE --> TE
AE --> VE
AU --> AE
AU --> F
AR --> AE
AR --> AU
AR --> F
LU --> AR
LU --> F
AC --> LU
AC --> F
LS --> AC
```

**Diagram sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)

**Section sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)

## Core Components
This section documents each failure type, its purpose, constructor parameters, and typical usage patterns.

- Failure (abstract)
  - Purpose: Base class for all failures. Provides a message and optional code.
  - Typical usage: Extend to create domain-specific failures.
  - Constructor parameters: message (required), code (optional).
  - Behavior: toString returns a formatted string including the message.

- ServerFailure
  - Purpose: Represents server-side errors (e.g., HTTP 5xx).
  - Typical usage: Wrap server errors with a human-readable message and numeric code.
  - Constructor parameters: message (optional), code (optional).
  - Notes: The code often corresponds to HTTP status codes.

- NetworkFailure
  - Purpose: Represents network connectivity issues.
  - Typical usage: Surface “no internet” or connectivity problems.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

- CacheFailure
  - Purpose: Represents caching errors (read/write failures).
  - Typical usage: Surface cache-related failures.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

- UnauthorizedFailure
  - Purpose: Represents unauthorized access attempts.
  - Typical usage: Surface authentication or authorization failures.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

- NotFoundFailure
  - Purpose: Represents resource not found scenarios.
  - Typical usage: Surface 404-like conditions.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

- TimeoutFailure
  - Purpose: Represents request timeouts.
  - Typical usage: Surface timeout events during network requests.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

- ValidationFailure
  - Purpose: Represents input validation errors.
  - Typical usage: Surface form or data validation failures.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

- UnknownFailure
  - Purpose: Represents unhandled or unexpected errors.
  - Typical usage: Catch-all for errors that do not match known categories.
  - Constructor parameters: message (optional).
  - Notes: Includes a predefined code constant.

Integration with Dartz Either:
- Repositories and use cases return Either<Failure, T>.
- Presentation consumes Either via fold to handle Left(Failure) and Right(T).
- This enables functional error handling and explicit error modeling.

**Section sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Architecture Overview
The Failure Types system integrates tightly with the application’s layered architecture. The flow below shows how exceptions are normalized to failures and propagated through the system.

```mermaid
sequenceDiagram
participant View as "LoginScreen"
participant Ctrl as "AuthController"
participant UseCase as "LoginUseCase"
participant Repo as "AuthRepositoryImpl"
participant Net as "DioClient"
participant Utils as "AppUtils"
View->>Ctrl : "login()"
Ctrl->>UseCase : "call(username, password)"
UseCase->>Repo : "login(username, password)"
Repo->>Net : "HTTP request"
Net-->>Repo : "DioException"
Repo->>Utils : "handleDioError(error)"
Utils-->>Repo : "AppException"
Repo->>Utils : "exceptionToFailure(AppException)"
Utils-->>Repo : "Failure"
Repo-->>UseCase : "Either<Failure, User>"
UseCase-->>Ctrl : "Either<Failure, User>"
Ctrl->>Ctrl : "fold(failure -> set message, user -> navigate)"
Ctrl-->>View : "UI updates with error or success"
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Detailed Component Analysis

### Failure Class Hierarchy
The Failure class is the foundation for all failure types. Concrete failures specialize it to represent specific error domains.

```mermaid
classDiagram
class Failure {
+String message
+String? code
+toString() String
}
class ServerFailure {
}
class NetworkFailure {
}
class CacheFailure {
}
class UnauthorizedFailure {
}
class NotFoundFailure {
}
class TimeoutFailure {
}
class ValidationFailure {
}
class UnknownFailure {
}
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

### Exception-to-Failure Conversion
AppUtils converts domain exceptions to failures. This ensures that downstream layers deal with Failure consistently.

```mermaid
flowchart TD
Start(["Exception received"]) --> CheckType["Check exception type"]
CheckType --> IsNetwork{"Is NetworkException?"}
IsNetwork --> |Yes| ToNF["Map to NetworkFailure"]
IsNetwork --> |No| IsServer{"Is ServerException?"}
IsServer --> |Yes| ToSF["Map to ServerFailure<br/>with code from statusCode"]
IsServer --> |No| IsUnauthorized{"Is UnauthorizedException?"}
IsUnauthorized --> |Yes| ToUF["Map to UnauthorizedFailure"]
IsUnauthorized --> |No| IsNotFound{"Is NotFoundException?"}
IsNotFound --> |Yes| ToNFF["Map to NotFoundFailure"]
IsNotFound --> |No| IsTimeout{"Is TimeoutException?"}
IsTimeout --> |Yes| ToTofF["Map to TimeoutFailure"]
IsTimeout --> |No| IsCache{"Is CacheException?"}
IsCache --> |Yes| ToCF["Map to CacheFailure"]
IsCache --> |No| IsValidation{"Is ValidationException?"}
IsValidation --> |Yes| ToVF["Map to ValidationFailure"]
IsValidation --> |No| ToUFz["Map to UnknownFailure"]
ToNF --> End(["Return Failure"])
ToSF --> End
ToUF --> End
ToNFF --> End
ToTofF --> End
ToCF --> End
ToVF --> End
ToUFz --> End
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

### Repository-Level Failure Propagation
Repositories catch domain exceptions, convert them to failures, and return Either<Failure, T>. They also handle unknown errors by wrapping them in UnknownFailure.

```mermaid
sequenceDiagram
participant Repo as "AuthRepositoryImpl"
participant DS as "AuthRemoteDataSource"
participant Utils as "AppUtils"
Repo->>DS : "login(...)"
DS-->>Repo : "throws AppException"
Repo->>Utils : "exceptionToFailure(AppException)"
Utils-->>Repo : "Failure"
Repo-->>Repo : "return Left(Failure)"
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### Use Case and Presentation Handling
Use cases forward repository results unchanged. Controllers and screens consume Either via fold to update UI state and show messages.

```mermaid
sequenceDiagram
participant Screen as "LoginScreen"
participant Ctrl as "AuthController"
participant UC as "LoginUseCase"
participant Repo as "AuthRepositoryImpl"
Screen->>Ctrl : "submit form"
Ctrl->>UC : "call(username, password)"
UC->>Repo : "login(...)"
Repo-->>UC : "Either<Failure, User>"
UC-->>Ctrl : "Either<Failure, User>"
Ctrl->>Ctrl : "fold(failure -> errorMessage = failure.message)"
Ctrl-->>Screen : "render error message"
```

**Diagram sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)

**Section sources**
- [login_screen.dart](file://lib/presentation/screens/auth/login_screen.dart#L1-L164)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)

### Network Layer Integration
The network client throws DioException on network errors. These propagate up so repositories can catch and convert them to failures.

```mermaid
flowchart TD
A["DioClient.get/post/put/delete"] --> B{"DioException thrown?"}
B --> |Yes| C["Re-throw DioException"]
B --> |No| D["Return Response"]
C --> E["Repository catches DioException"]
E --> F["AppUtils.handleDioError(error)"]
F --> G["AppException"]
G --> H["AppUtils.exceptionToFailure(AppException)"]
H --> I["Failure"]
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)

## Dependency Analysis
The Failure Types system exhibits clean separation of concerns:
- Core defines Failure and concrete failure types.
- Domain exceptions mirror failures but live in the domain layer.
- AppUtils bridges exceptions to failures.
- Data repositories depend on AppUtils to normalize errors.
- Domain use cases depend on repositories and propagate Either.
- Presentation depends on use cases and displays messages from failures.

```mermaid
graph LR
Failures["Failures (core)"] --> Exceptions["Exceptions (domain)"]
Exceptions --> AppUtils["AppUtils"]
AppUtils --> Repositories["Repositories"]
Repositories --> UseCases["UseCases"]
UseCases --> Presentation["Presentation"]
```

**Diagram sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

**Section sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Performance Considerations
- Prefer specific failure types to enable targeted UI handling and analytics tagging.
- Avoid excessive string concatenation in failure messages; keep them concise and localized.
- Reuse predefined codes for consistent monitoring and alerting.
- Keep conversion logic in AppUtils centralized to minimize duplication and maintain consistency.

## Troubleshooting Guide
Common issues and resolutions:
- Unexpected generic errors: Ensure repositories catch AppException and convert via AppUtils.exceptionToFailure to produce a typed Failure.
- Network timeouts: Verify DioClient timeouts align with AppConstants and that AppUtils.handleDioError maps timeout errors to TimeoutFailure.
- Authentication failures: Confirm UnauthorizedException is mapped to UnauthorizedFailure and surfaced appropriately in the UI.
- Resource not found: Ensure NotFoundException is mapped to NotFoundFailure and handled gracefully.
- Cache errors: Confirm CacheException is mapped to CacheFailure and retried or recovered as needed.
- Unknown errors: If an exception is not covered by the converter, it falls back to UnknownFailure; add a new branch in AppUtils.exceptionToFailure to improve specificity.

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L32)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)

## Conclusion
The Failure Types system provides a robust, extensible foundation for error handling across the application. By modeling errors as typed failures and propagating them via Dartz Either, the system encourages explicit error handling, improves maintainability, and simplifies UI feedback. Use the provided failure types for common scenarios, rely on AppUtils for conversions, and extend the system by adding new failure types and exception-to-failure mappings as needed.