# Network Client Configuration

<cite>
**Referenced Files in This Document**
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [network_info.dart](file://lib/core/network/network_info.dart)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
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
This document provides comprehensive documentation for the network client configuration and HTTP communication layer of the application. It focuses on the Dio-based HTTP client implementation, including base URL configuration, interceptor setup for authentication headers and error handling, timeout settings, and request/response transformation. It also documents the NetworkInfo class for connectivity monitoring, including network status detection and offline mode handling. Practical examples illustrate HTTP client initialization, interceptor chain configuration, error response handling, and network connectivity checking. Security considerations, logging strategies, and performance optimization techniques for network operations are addressed to help developers maintain robust and efficient networking capabilities.

## Project Structure
The network layer is organized under the core module with supporting constants, error handling, and data sources. The HTTP client is encapsulated in a dedicated class, while connectivity checks are handled by a separate abstraction. Data sources consume the HTTP client and apply network checks before performing requests.

```mermaid
graph TB
subgraph "Core Layer"
DC["DioClient<br/>(HTTP Client)"]
NI["NetworkInfo<br/>(Connectivity)"]
AE["ApiEndpoints<br/>(Base URL & Routes)"]
AC["AppConstants<br/>(Timeouts & Keys)"]
EX["Exceptions<br/>(Error Types)"]
FL["Failures<br/>(Domain Failures)"]
end
subgraph "Data Layer"
ARDS["AuthRemoteDataSourceImpl"]
PRDS["PostRemoteDataSourceImpl"]
end
DC --> AE
DC --> AC
ARDS --> DC
PRDS --> DC
ARDS --> NI
PRDS --> NI
ARDS --> EX
PRDS --> EX
ARDS --> FL
PRDS --> FL
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)

## Core Components
- DioClient: Encapsulates the Dio HTTP client with base URL, timeouts, headers, and interceptors. Provides convenience methods for GET, POST, PUT, and DELETE requests.
- NetworkInfo: Abstraction for network connectivity checks and offline mode handling.
- ApiEndpoints: Centralized constants for base URL and endpoint routes.
- AppConstants: Centralized constants for timeouts and keys.
- Exceptions and Failures: Domain-specific error types and failure wrappers for consistent error handling.

Key responsibilities:
- Configure HTTP client defaults and interceptors.
- Enforce connectivity checks before network calls.
- Translate HTTP errors into domain-appropriate exceptions/failures.
- Provide structured logging during development.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L4-L30)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Architecture Overview
The HTTP communication layer follows a layered architecture:
- Presentation layer triggers actions.
- Domain repositories orchestrate use cases.
- Data sources perform network operations via the HTTP client.
- NetworkInfo ensures connectivity before requests.
- Errors are normalized into domain exceptions/failures.

```mermaid
sequenceDiagram
participant Repo as "AuthRepositoryImpl"
participant RDS as "AuthRemoteDataSourceImpl"
participant Net as "NetworkInfo"
participant Client as "DioClient"
participant API as "Remote API"
Repo->>RDS : "login(username, password)"
RDS->>Net : "checkConnection()"
Net-->>RDS : "isConnected"
RDS->>Client : "POST /auth/login"
Client->>API : "HTTP Request"
API-->>Client : "HTTP Response"
Client-->>RDS : "Response"
RDS-->>Repo : "UserModel or Exception"
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L34)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L66)
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L29)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L90)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L7-L8)

## Detailed Component Analysis

### DioClient Implementation
DioClient initializes the HTTP client with:
- Base URL from ApiEndpoints.
- Connect and receive timeouts from AppConstants.
- Default headers for JSON content type.
- Interceptor chain:
  - Authentication header interceptor placeholder.
  - Response interceptor placeholder.
  - Error interceptor placeholder.
  - Logging interceptor enabled in debug mode.

Request helpers:
- GET, POST, PUT, DELETE methods wrap Dio’s request methods and rethrow DioException to preserve error semantics.

```mermaid
classDiagram
class DioClient {
-Dio _dio
+DioClient()
+Dio get dio()
+Future~Response~ get(path, queryParameters, options)
+Future~Response~ post(path, data, queryParameters, options)
+Future~Response~ put(path, data, queryParameters, options)
+Future~Response~ delete(path, data, queryParameters, options)
}
class ApiEndpoints {
<<constants>>
+String baseUrl
+String login
+String products
+String posts
+String users
}
class AppConstants {
<<constants>>
+int connectTimeout
+int receiveTimeout
}
DioClient --> ApiEndpoints : "uses base URL"
DioClient --> AppConstants : "uses timeouts"
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L132)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L8-L50)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L54-L130)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L4)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L17-L18)

### NetworkInfo Connectivity Monitoring
NetworkInfo defines:
- isConnected getter returning a future boolean based on connectivity result.
- checkConnection method throwing a NetworkException if offline.

Implementation uses ConnectivityPlus to detect connectivity status and maps “none” to offline.

```mermaid
classDiagram
class NetworkInfo {
<<abstract>>
+Future~bool~ get isConnected()
+Future~void~ checkConnection()
}
class NetworkInfoImpl {
-Connectivity _connectivity
+NetworkInfoImpl(_connectivity)
+Future~bool~ get isConnected()
+Future~void~ checkConnection()
}
NetworkInfo <|.. NetworkInfoImpl
NetworkInfoImpl --> NetworkException : "throws on offline"
```

**Diagram sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L4-L29)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L25-L32)

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L9-L29)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L25-L32)

### HTTP Client Initialization and Interceptor Chain
Initialization steps:
- Create Dio with BaseOptions containing base URL, connect/receive timeouts, and default headers.
- Add InterceptorsWrapper for onRequest/onResponse/onError hooks (placeholders for auth token injection and response transformation).
- Add LogInterceptor for request/response/error logging in debug mode.

Example usage locations:
- AuthRemoteDataSourceImpl performs a POST request after checking connectivity.
- PostRemoteDataSourceImpl performs GET requests with query parameters after checking connectivity.

```mermaid
sequenceDiagram
participant RDS as "AuthRemoteDataSourceImpl"
participant Net as "NetworkInfo"
participant Client as "DioClient"
participant API as "Remote API"
RDS->>Net : "checkConnection()"
Net-->>RDS : "void"
RDS->>Client : "post('/auth/login', data, options)"
Client->>API : "HTTP POST"
API-->>Client : "HTTP Response"
Client-->>RDS : "Response"
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L66)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L72-L90)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L7-L8)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L8-L50)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L66)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L16-L94)

### Error Response Handling
Error handling strategy:
- Data sources catch DioException and map connection errors/timeouts to NetworkException.
- Other HTTP errors are mapped to ServerException with optional status codes/messages.
- Non-Dio errors are wrapped in ServerException.
- Repositories convert AppException instances to domain Failures using a utility.

```mermaid
flowchart TD
Start(["Remote Data Source Method"]) --> CheckConn["Check Connectivity"]
CheckConn --> MakeReq["Make HTTP Request"]
MakeReq --> RespOK{"HTTP 200 OK?"}
RespOK --> |Yes| Parse["Parse Response to Model"]
RespOK --> |No| BuildSE["Build ServerException"]
BuildSE --> ThrowSE["Throw ServerException"]
MakeReq --> CatchDio{"DioException?"}
CatchDio --> |Yes| MapNet{"Connection Error/Timeout?"}
MapNet --> |Yes| BuildNE["Build NetworkException"]
BuildNE --> ThrowNE["Throw NetworkException"]
MapNet --> |No| BuildSE2["Build ServerException"]
BuildSE2 --> ThrowSE2["Throw ServerException"]
CatchDio --> |No| BuildSE3["Build ServerException"]
BuildSE3 --> ThrowSE3["Throw ServerException"]
Parse --> End(["Return Model"])
ThrowSE --> End
ThrowNE --> End
ThrowSE2 --> End
ThrowSE3 --> End
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L47-L65)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L47-L91)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L70)
- [failures.dart](file://lib/core/errors/failures.dart#L14-L84)

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L47-L65)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L47-L91)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L70)
- [failures.dart](file://lib/core/errors/failures.dart#L14-L84)

### Network Connectivity Checking
Usage pattern:
- Data sources call NetworkInfo.checkConnection() before making requests.
- If offline, a NetworkException is thrown immediately, preventing unnecessary network calls.

```mermaid
sequenceDiagram
participant DS as "PostRemoteDataSourceImpl"
participant NI as "NetworkInfo"
participant EX as "NetworkException"
DS->>NI : "checkConnection()"
NI->>NI : "isConnected"
alt Not Connected
NI-->>DS : "throws NetworkException"
else Connected
NI-->>DS : "returns"
end
```

**Diagram sources**
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L27-L27)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L25-L32)

**Section sources**
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L27-L27)
- [network_info.dart](file://lib/core/network/network_info.dart#L14-L28)

## Dependency Analysis
The network layer exhibits clean separation of concerns:
- DioClient depends on ApiEndpoints and AppConstants for configuration.
- Data sources depend on DioClient and NetworkInfo for HTTP and connectivity.
- Exceptions and Failures provide a unified error model across layers.

```mermaid
graph LR
DC["DioClient"] --> AE["ApiEndpoints"]
DC --> AC["AppConstants"]
ARDS["AuthRemoteDataSourceImpl"] --> DC
PRDS["PostRemoteDataSourceImpl"] --> DC
ARDS --> NI["NetworkInfo"]
PRDS --> NI
ARDS --> EX["Exceptions"]
PRDS --> EX
ARDS --> FL["Failures"]
PRDS --> FL
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L50)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L18)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L20)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L29)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L50)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L18)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L20)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L29)

## Performance Considerations
- Timeouts: Configure connect and receive timeouts appropriately to avoid blocking threads and to fail fast on slow networks.
- Logging: Enable LogInterceptor only in debug builds to minimize overhead in production.
- Request/response transformation: Keep transformations lightweight; avoid heavy parsing or serialization in hot paths.
- Concurrency: Use appropriate concurrency controls at higher layers (e.g., repositories) to prevent excessive simultaneous requests.
- Caching: Integrate caching strategies at the data layer to reduce redundant network calls.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- No internet connection: Ensure NetworkInfo.checkConnection() is called before requests; handle NetworkException gracefully in UI.
- Authentication tokens: Implement token injection in the authentication interceptor placeholder within DioClient.
- Timeout errors: Adjust AppConstants timeouts based on network conditions; consider retry policies at higher layers.
- Unexpected errors: Inspect DioException types and map them to appropriate exceptions/failures for consistent handling.

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L63-L70)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L17-L18)

## Conclusion
The network client configuration leverages Dio for reliable HTTP communication, with centralized configuration for base URL and timeouts, a flexible interceptor chain, and robust error handling through domain-specific exceptions and failures. NetworkInfo provides essential connectivity checks, enabling offline-aware behavior. By following the documented patterns and applying the recommended performance and security practices, developers can maintain a scalable and resilient networking layer.