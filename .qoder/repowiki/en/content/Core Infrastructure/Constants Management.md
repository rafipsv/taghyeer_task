# Constants Management

<cite>
**Referenced Files in This Document**
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [main.dart](file://lib/main.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart)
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
This document provides comprehensive documentation for the Constants Management system in the Taghyeer Task application. It explains how application-wide constants are organized, named, and accessed across the codebase. The system centralizes configuration values such as app metadata, storage keys, pagination defaults, timeout durations, and default credentials. By consolidating these values in dedicated constant classes, the application ensures consistency, maintainability, and ease of configuration updates.

## Project Structure
The constants are organized under a dedicated folder with two primary files:
- App-level constants: define application metadata, storage keys, pagination defaults, timeouts, and default credentials.
- API endpoint constants: define base URLs and endpoint paths used by the networking layer.

```mermaid
graph TB
subgraph "Constants Layer"
AC["AppConstants<br/>lib/core/constants/app_constants.dart"]
AE["ApiEndpoints<br/>lib/core/constants/api_endpoints.dart"]
end
subgraph "Usage Across Application"
MAIN["main.dart"]
DIO["DioClient<br/>lib/core/network/dio_client.dart"]
AUTH_LOCAL["AuthLocalDataSourceImpl<br/>lib/data/datasources/auth_local_datasource.dart"]
POST_CTRL["PostController<br/>lib/app/controllers/post_controller.dart"]
PRODUCT_CTRL["ProductController<br/>lib/app/controllers/product_controller.dart"]
THEME_CTRL["ThemeController<br/>lib/app/theme/theme_controller.dart"]
end
AC --> MAIN
AC --> AUTH_LOCAL
AC --> POST_CTRL
AC --> PRODUCT_CTRL
AC --> THEME_CTRL
AE --> DIO
```

**Diagram sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [main.dart](file://lib/main.dart#L10-L28)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L50)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L6-L94)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L6-L94)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L6-L50)

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)

## Core Components
The Constants Management system consists of two core classes:

- AppConstants: Centralizes application-wide constants including:
  - App metadata: application name
  - Storage keys: user data, theme mode, authentication token
  - Pagination defaults: default limit and initial skip
  - Timeouts: connection and receive timeouts
  - Default credentials: username and password for testing

- ApiEndpoints: Centralizes API endpoint definitions including:
  - Base URL for API requests
  - Endpoint paths for authentication, products, posts, and users

These constants are accessed via direct static imports across the application, ensuring consistent behavior and centralized configuration.

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)

## Architecture Overview
The constants are consumed by multiple layers of the application:
- Initialization and UI: main.dart reads storage keys to determine initial routes and sets the app title from AppConstants.
- Data layer: AuthLocalDataSourceImpl uses storage keys to cache and retrieve user data and tokens.
- Presentation layer: PostController and ProductController use pagination defaults for loading lists.
- Network layer: DioClient uses the base URL and timeout constants to configure HTTP client behavior.

```mermaid
sequenceDiagram
participant Main as "main.dart"
participant Storage as "GetStorage"
participant ThemeCtrl as "ThemeController"
participant AuthLocal as "AuthLocalDataSourceImpl"
participant PostCtrl as "PostController"
participant ProductCtrl as "ProductController"
participant Dio as "DioClient"
Main->>Storage : Read userKey
Main->>Main : Set initialRoute based on userKey
ThemeCtrl->>Storage : Read themeKey
ThemeCtrl->>ThemeCtrl : Set themeMode
AuthLocal->>Storage : Read/Write userKey/tokenKey
PostCtrl->>PostCtrl : Use defaultLimit/initialSkip
ProductCtrl->>ProductCtrl : Use defaultLimit/initialSkip
Dio->>Dio : Configure baseUrl/connectTimeout/receiveTimeout
```

**Diagram sources**
- [main.dart](file://lib/main.dart#L10-L28)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L28)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L26-L42)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L38-L54)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L38-L54)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L8-L22)

## Detailed Component Analysis

### AppConstants Analysis
AppConstants organizes constants into logical groups with clear comments. The class follows a singleton-like pattern with a private constructor and static members, ensuring immutability and preventing instantiation.

Key characteristics:
- Naming convention: PascalCase for class names, UPPER_SNAKE_CASE for constants
- Grouping: Comments separate logical sections (App Info, Storage Keys, Pagination, Timeouts, Default Credentials)
- Immutability: All constants are declared as static const
- Accessibility: Used across main.dart, data sources, controllers, and theme management

Usage patterns observed:
- Storage keys are consistently used for caching user data and theme preferences
- Pagination defaults are applied uniformly in list controllers
- Timeouts are configured in the HTTP client initialization

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)

### ApiEndpoints Analysis
ApiEndpoints defines the base URL and endpoint paths for different resource categories. This separation allows the networking layer to remain flexible while keeping endpoint definitions centralized.

Key characteristics:
- Single responsibility: Contains only endpoint-related constants
- Consistent structure: Base URL plus resource-specific paths
- Reusability: Imported by the HTTP client and remote data sources

Integration points:
- Base URL is used by DioClient for all HTTP requests
- Endpoint paths are appended to the base URL in remote data sources

**Section sources**
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)

### Usage Patterns Across the Application
The constants are accessed through direct imports in multiple files:

- main.dart: Uses AppConstants.appName for the app title and AppConstants.userKey for route determination
- AuthLocalDataSourceImpl: Uses AppConstants.userKey and AppConstants.tokenKey for caching and retrieving user data
- PostController and ProductController: Use AppConstants.defaultLimit and AppConstants.initialSkip for pagination
- ThemeController: Uses AppConstants.themeKey for persisting theme preferences
- DioClient: Uses ApiEndpoints.baseUrl and AppConstants.connectTimeout/receiveTimeout for HTTP client configuration

Best practices demonstrated:
- Centralized access: All constants are imported locally where needed
- Consistent naming: Storage keys and endpoint paths are used consistently across the codebase
- Type safety: Constants are strongly typed (String, int) ensuring compile-time checks

**Section sources**
- [main.dart](file://lib/main.dart#L20-L22)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L26-L42)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L38-L54)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L38-L54)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L21-L28)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L10-L15)

## Dependency Analysis
The constants layer creates intentional dependencies across the application:

```mermaid
graph LR
AC["AppConstants"] --> MAIN["main.dart"]
AC --> AUTH_LOCAL["AuthLocalDataSourceImpl"]
AC --> POST_CTRL["PostController"]
AC --> PRODUCT_CTRL["ProductController"]
AC --> THEME_CTRL["ThemeController"]
AE["ApiEndpoints"] --> DIO["DioClient"]
subgraph "Constants Layer"
AC
AE
end
subgraph "Application Layers"
MAIN
AUTH_LOCAL
POST_CTRL
PRODUCT_CTRL
THEME_CTRL
DIO
end
```

**Diagram sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [main.dart](file://lib/main.dart#L6-L7)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L3-L4)
- [post_controller.dart](file://lib/app/controllers/post_controller.dart#L1-L2)
- [product_controller.dart](file://lib/app/controllers/product_controller.dart#L1-L2)
- [theme_controller.dart](file://lib/app/theme/theme_controller.dart#L3-L4)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L3)

Dependency characteristics:
- Low coupling: Each module imports only the constants it needs
- High cohesion: Related constants are grouped logically
- No circular dependencies: Constants are pure values with no cross-references

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)

## Performance Considerations
- Compile-time evaluation: Using const ensures constants are evaluated at compile time, minimizing runtime overhead
- Memory efficiency: Static constants avoid repeated allocations during runtime
- Network performance: Centralized timeout configuration ensures consistent network behavior across the application
- Caching efficiency: Storage keys are reused consistently, reducing potential lookup errors and improving cache hit rates

## Troubleshooting Guide
Common issues and resolutions related to constants management:

- Inconsistent storage keys: Ensure all references use the exact same key strings defined in AppConstants.userKey, AppConstants.themeKey, and AppConstants.tokenKey
- Pagination inconsistencies: Verify that defaultLimit and initialSkip are used consistently across list controllers
- Timeout configuration: Check that connectTimeout and receiveTimeout values in milliseconds match the intended behavior
- Endpoint mismatches: Confirm that ApiEndpoints.baseUrl and endpoint paths are correctly referenced in remote data sources
- Import errors: Ensure proper import paths for constants files in all modules that use them

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L5-L22)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L16)

## Conclusion
The Constants Management system in Taghyeer Task demonstrates effective configuration management through centralized, immutable constants. The clear separation between AppConstants and ApiEndpoints, combined with consistent naming conventions and widespread usage patterns, ensures maintainability and reduces configuration drift. This approach supports easy maintenance, predictable behavior, and simplified testing by providing a single source of truth for all configurable values.