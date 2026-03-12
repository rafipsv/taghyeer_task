# Error Handling and Exceptions

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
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
This document explains the Error Handling and Exceptions system used throughout the application. It covers the exception hierarchy, failure types, error propagation patterns, and how functional programming concepts from the Dartz Either type are applied to manage errors consistently across layers. It also provides guidance on when to use exceptions versus failures, how to create custom exceptions, wrap errors, and recover from common error scenarios.

## Project Structure
The error handling system is organized into distinct layers:
- Core error model: exceptions and failures define typed error categories.
- Utilities: conversion helpers transform low-level errors into domain failures.
- Data layer: repositories catch exceptions and return Either<Failure, T>.
- Domain layer: use cases operate purely on Either<Failure, T>.
- Presentation layer: controllers fold Either to display messages and update UI state.

```mermaid
graph TB
subgraph "Core"
EX["exceptions.dart<br/>AppException + subclasses"]
FL["failures.dart<br/>Failure + subclasses"]
AU["app_utils.dart<br/>AppException -> Failure"]
end
subgraph "Network"
DC["dio_client.dart<br/>Dio client wrapper"]
end
subgraph "Data"
AR["auth_repository_impl.dart"]
PR["post_repository_impl.dart"]
PRR["product_repository_impl.dart"]
end
subgraph "Domain"
UR["auth_repository.dart"]
GPCU["get_posts_usecase.dart"]
end
subgraph "Presentation"
AC["auth_controller.dart"]
end
DC --> AU
AU --> AR
AU --> PR
AU --> PRR
AR --> UR
PR --> GPCU
PRR --> GPCU
AC --> GPCU
```

**Diagram sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L56-L58)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Core Components
- AppException and subclasses represent low-level, platform-specific or transport-level errors (e.g., network, server, cache, timeouts, unauthorized, validation).
- Failure and subclasses represent domain-level errors suitable for use cases and UI layers.
- AppUtils converts AppException into Failure and provides helpers for validation and text truncation.
- Repositories catch AppException and map it to Failure via AppUtils, returning Either<Failure, T>.
- Use cases accept and propagate Either<Failure, T> without mixing exception types.
- Controllers fold Either to update UI state and show messages.

Key responsibilities:
- exceptions.dart: Defines the taxonomy of transport-level errors.
- failures.dart: Defines the taxonomy of domain-level errors.
- app_utils.dart: Centralized mapping and validation utilities.
- repositories: Catch exceptions and return Either<Failure, T>.
- use cases: Purely functional composition over Either<Failure, T>.
- controllers: UI-driven error handling via fold.

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L14-L30)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L14-L30)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L64-L81)

## Architecture Overview
The system follows a layered architecture with explicit separation between transport-level exceptions and domain-level failures. The Dartz Either type enforces error handling at compile-time across layers.

```mermaid
sequenceDiagram
participant View as "AuthController"
participant UseCase as "LoginUseCase"
participant Repo as "AuthRepositoryImpl"
participant DS as "AuthRemoteDataSource"
participant Net as "DioClient"
participant Utils as "AppUtils"
View->>UseCase : "call(username, password)"
UseCase->>Repo : "login(username, password)"
Repo->>DS : "login(...)"
DS->>Net : "HTTP request"
Net-->>DS : "DioException or Response"
DS-->>Repo : "throws AppException or returns data"
Repo->>Utils : "exceptionToFailure(AppException)"
Utils-->>Repo : "Failure"
Repo-->>UseCase : "Either<Failure, User>"
UseCase-->>View : "Either<Failure, User>"
View->>View : "fold(failure -> show message,<br/>success -> navigate)"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L6-L16)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L90)

## Detailed Component Analysis

### Exception Hierarchy and Failure Types
- AppException is the base for transport-level errors. Subclasses capture specific failure modes (network, server, cache, unauthorized, not found, timeout, validation).
- Failure is the domain-level counterpart. Subclasses mirror AppException categories but carry domain semantics and optional codes.
- AppUtils.exceptionToFailure maps AppException to Failure deterministically.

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
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

### Error Conversion and Mapping
- AppUtils.handleDioError converts DioException into AppException based on type and status code.
- AppUtils.exceptionToFailure converts AppException into Failure for domain use.

```mermaid
flowchart TD
Start(["DioException"]) --> TypeCheck["Check error.type"]
TypeCheck --> Timeout{"Timeout?"}
Timeout --> |Yes| MakeTimeout["Create TimeoutException"]
Timeout --> |No| BadResponse{"badResponse?"}
BadResponse --> |Yes| StatusCheck["Check response.statusCode"]
StatusCheck --> Four00["400 -> AppException(400)"]
StatusCheck --> Four01["401 -> UnauthorizedException"]
StatusCheck --> Four03["403 -> AppException(403)"]
StatusCheck --> Four04["404 -> NotFoundException"]
StatusCheck --> FiveXX{"500/502/503?"}
FiveXX --> |Yes| MakeServer["Create ServerException(status)"]
FiveXX --> |No| DefaultServer["Create ServerException(default)"]
BadResponse --> |No| OtherTypes["cancel/connectionError/badCertificate/unknown"]
OtherTypes --> MakeOther["Create AppException"]
MakeTimeout --> End(["AppException"])
MakeServer --> End
DefaultServer --> End
Four00 --> End
Four01 --> End
Four03 --> End
Four04 --> End
MakeOther --> End
```

**Diagram sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L75)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L75)

### Repository Layer Error Propagation
Repositories catch AppException and convert it to Failure using AppUtils.exceptionToFailure, then return Either<Failure, T>. Unknown errors are captured and mapped to UnknownFailure.

```mermaid
sequenceDiagram
participant Repo as "AuthRepositoryImpl"
participant DS as "AuthRemoteDataSource"
participant Utils as "AppUtils"
Repo->>DS : "login(...)"
DS-->>Repo : "throws AppException or returns User"
alt throws AppException
Repo->>Utils : "exceptionToFailure(AppException)"
Utils-->>Repo : "Failure"
Repo-->>Repo : "return Left(Failure)"
else returns User
Repo-->>Repo : "return Right(User)"
end
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L14-L30)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L14-L30)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L77-L99)

### Use Case Composition with Either
Use cases return Either<Failure, T>, enabling pure composition without throwing exceptions. They delegate to repositories and pass failures upstream unchanged.

```mermaid
sequenceDiagram
participant Ctrl as "AuthController"
participant UseCase as "LoginUseCase"
participant Repo as "AuthRepository"
Ctrl->>UseCase : "call(username, password)"
UseCase->>Repo : "login(...)"
Repo-->>UseCase : "Either<Failure, User>"
UseCase-->>Ctrl : "Either<Failure, User>"
Ctrl->>Ctrl : "fold(failure -> update errorMessage,<br/>success -> navigate)"
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L64-L81)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L6-L16)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L5-L18)

**Section sources**
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L64-L81)

### Presentation Layer Handling
Controllers fold Either to update observable state and display messages. This keeps UI logic free of exception handling and focused on user feedback.

```mermaid
flowchart TD
Start(["result.fold"]) --> Left["Left(Failure)"]
Left --> SetMsg["Set errorMessage = failure.message"]
SetMsg --> HideLoading["Set isLoading = false"]
Start --> Right["Right(T)"]
Right --> UpdateUI["Update user state and navigate"]
UpdateUI --> HideLoading
```

**Diagram sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)

**Section sources**
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L58-L81)

## Dependency Analysis
- Dartz is used across repositories and use cases to represent success/failure via Either<Failure, T>.
- AppException and Failure are the bridge between transport-level and domain-level concerns.
- AppUtils centralizes conversion logic, reducing duplication and ensuring consistency.
- DioClient delegates HTTP concerns and logs errors; repositories translate them into domain failures.

```mermaid
graph LR
DIO["DioClient"] --> APP["AppUtils.handleDioError"]
APP --> EXC["AppException"]
EXC --> MAP["AppUtils.exceptionToFailure"]
MAP --> FAL["Failure"]
FAL --> REP["Repositories (Either<Failure,T>)"]
REP --> USE["UseCases (Either<Failure,T>)"]
USE --> CTRL["Controllers (fold)"]
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L56-L58)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L1-L115)

## Performance Considerations
- Prefer mapping low-level errors early to domain failures to avoid repeated conversions.
- Keep Either boundaries clean to prevent unnecessary allocations and branching.
- Use concise failure messages for UI to reduce rendering overhead.
- Avoid catching and rethrowing exceptions unnecessarily; let repositories handle mapping.

## Troubleshooting Guide
Common scenarios and strategies:
- Network errors: AppUtils maps connection errors to NetworkException and then to NetworkFailure. Ensure connectivity checks and retry policies are applied at the presentation layer.
- Authentication failures: UnauthorizedException maps to UnauthorizedFailure; controllers should clear stored tokens and route to login.
- Server errors: ServerException maps to ServerFailure with optional status code; log the code and show user-friendly messages.
- Timeouts: TimeoutException maps to TimeoutFailure; present retry prompts and consider exponential backoff.
- Unknown errors: Catch-all UnknownFailure; log stack traces and surface a generic error message to users.
- Validation errors: ValidationException maps to ValidationFailure; display field-specific hints in forms.

Debugging tips:
- Inspect the Failure.code and message to quickly categorize issues.
- Use Dio’s logging interceptor to capture request/response details during development.
- Verify that repositories consistently wrap exceptions and return Either<Failure, T>.

Recovery mechanisms:
- Retry logic for transient failures (timeouts, network).
- Redirect to login for unauthorized sessions.
- Fallback to cached data when CacheException occurs.
- Graceful degradation in UI when UnknownFailure appears.

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L8-L99)
- [auth_controller.dart](file://lib/app/controllers/auth_controller.dart#L69-L80)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)

## Conclusion
The application employs a robust, layered error handling strategy:
- Transport-level errors are modeled as AppException and mapped to domain-level Failure via AppUtils.
- Repositories consistently return Either<Failure, T>, enforcing error handling at every boundary.
- Use cases remain pure by composing over Either<Failure, T>.
- Controllers fold Either to drive UI updates and user feedback.
This design ensures predictable error propagation, clear separation of concerns, and maintainable error handling across all architectural layers.