# Network Configuration

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [main.dart](file://main.dart)
- [app_constants.dart](file://lib/core/constants/app_constants.dart)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [dio_client.dart](file://lib/core/network/dio_client.dart)
- [network_info.dart](file://lib/core/network/network_info.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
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
This document describes the Network Configuration system used by the application. It focuses on the Dio HTTP client setup, interceptor configuration, and network request handling. It also documents the network connectivity monitoring implementation, offline detection mechanisms, timeout configurations, retry policies, and error handling strategies. Examples of API client configuration, request/response transformation, and authentication header management are provided, along with security considerations, debugging techniques, and performance optimization recommendations.

## Project Structure
The network configuration is organized around a small set of cohesive modules:
- HTTP client wrapper and interceptors
- Connectivity and offline detection
- Endpoint definitions
- Constants for timeouts and keys
- Remote data sources that orchestrate requests and handle errors
- Error and failure abstractions

```mermaid
graph TB
subgraph "HTTP Layer"
DC["DioClient<br/>BaseOptions, Interceptors"]
AE["ApiEndpoints<br/>URL constants"]
AC["AppConstants<br/>timeouts, keys"]
end
subgraph "Connectivity"
NI["NetworkInfo<br/>isConnected, checkConnection"]
end
subgraph "Data Sources"
AR["AuthRemoteDataSourceImpl"]
PRD["ProductRemoteDataSourceImpl"]
POS["PostRemoteDataSourceImpl"]
end
subgraph "Errors"
EX["Exceptions"]
FL["Failures"]
end
DC --> AE
DC --> AC
AR --> DC
PRD --> DC
POS --> DC
AR --> NI
PRD --> NI
POS --> NI
AR --> EX
PRD --> EX
POS --> EX
AR --> FL
PRD --> FL
POS --> FL
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L44-L49)
- [main.dart](file://main.dart#L1-L54)

## Core Components
- DioClient: Centralized HTTP client with base options, interceptors, and convenience methods for CRUD operations.
- NetworkInfo: Abstraction for connectivity checks and offline detection.
- ApiEndpoints: URL constants for endpoints.
- AppConstants: Global constants for timeouts and storage keys.
- Remote data sources: Implementations that orchestrate requests, enforce connectivity, transform responses, and raise typed exceptions/failures.
- Exceptions and Failures: Typed error models for consistent error handling.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Architecture Overview
The network architecture follows a layered pattern:
- Data sources depend on Dio and NetworkInfo.
- DioClient encapsulates BaseOptions and interceptors.
- Remote data sources perform connectivity checks, execute requests, and convert raw responses to domain models.
- Errors are normalized via typed exceptions and failures.

```mermaid
sequenceDiagram
participant DS as "RemoteDataSource"
participant NI as "NetworkInfo"
participant DC as "DioClient"
participant API as "DummyJSON API"
DS->>NI : "checkConnection()"
NI-->>DS : "connected?"
DS->>DC : "POST /auth/login with body"
DC->>API : "HTTP Request"
API-->>DC : "HTTP Response"
DC-->>DS : "Response"
DS->>DS : "Parse JSON -> Domain Model"
DS-->>Caller : "Success"
Note over DS,API : "On connectivity or timeout errors,<br/>typed exceptions are thrown"
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [network_info.dart](file://lib/core/network/network_info.dart#L20-L28)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L72-L90)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L7-L8)

## Detailed Component Analysis

### Dio HTTP Client Setup and Interceptors
- BaseOptions:
  - Base URL is configured from endpoint constants.
  - Connect timeout and receive timeout are configured from constants.
  - Default headers include Content-Type and Accept set to application/json.
- Interceptors:
  - Custom InterceptorsWrapper for request/response/error hooks. The current implementation forwards requests unchanged; authentication token injection is indicated as a placeholder for future enhancement.
  - LogInterceptor enabled for debug builds to log requests, request bodies, response bodies, and errors.

```mermaid
classDiagram
class DioClient {
- Dio _dio
+ DioClient()
+ get dio : Dio
+ get(path, queryParameters, options) Future~Response~
+ post(path, data, queryParameters, options) Future~Response~
+ put(path, data, queryParameters, options) Future~Response~
+ delete(path, data, queryParameters, options) Future~Response~
}
class ApiEndpoints {
<<constants>>
}
class AppConstants {
<<constants>>
}
DioClient --> ApiEndpoints : "uses baseUrl"
DioClient --> AppConstants : "uses timeouts"
```

**Diagram sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L5-L52)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L8-L50)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4)

### Network Connectivity Monitoring and Offline Detection
- NetworkInfo interface exposes isConnected and checkConnection.
- NetworkInfoImpl uses platform connectivity plugin to detect connectivity state.
- checkConnection throws a NetworkException when no connectivity is detected.

```mermaid
flowchart TD
Start(["Call checkConnection"]) --> Fetch["Fetch connectivity result"]
Fetch --> IsNone{"Result == none?"}
IsNone --> |Yes| Throw["Throw NetworkException"]
IsNone --> |No| ReturnTrue["Return true"]
Throw --> End(["End"])
ReturnTrue --> End
```

**Diagram sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L14-L28)

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L4-L29)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L25-L32)

### Timeout Configuration
- Connect timeout and receive timeout are defined as constants and applied to Dio BaseOptions.
- These values are shared across all HTTP requests made via DioClient.

**Section sources**
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L12-L15)

### Retry Policies
- No explicit retry policy is implemented in the current codebase.
- The system relies on application-level retry logic or external mechanisms if needed.

[No sources needed since this section provides general guidance derived from absence of implementation]

### Error Handling Strategies
- Remote data sources wrap Dio calls in try/catch blocks and translate DioException types into typed exceptions.
- Connectivity errors and timeouts are mapped to NetworkException.
- Non-200 responses are mapped to ServerException with extracted messages and status codes.
- Generic errors are captured and wrapped as ServerException.

```mermaid
flowchart TD
Enter(["RemoteDataSource method"]) --> ConnCheck["checkConnection()"]
ConnCheck --> TryReq["Try Dio request"]
TryReq --> RespOK{"HTTP 200 OK?"}
RespOK --> |Yes| Parse["Parse JSON -> Domain model"]
RespOK --> |No| ServerEx["Throw ServerException"]
TryReq --> CatchDio{"DioException?"}
CatchDio --> |Yes| MapErr["Map to NetworkException or ServerException"]
CatchDio --> |No| GenEx["Wrap as ServerException"]
Parse --> Done(["Return result"])
ServerEx --> Done
MapErr --> Done
GenEx --> Done
```

**Diagram sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L24-L65)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L26-L61)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L26-L61)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L70)

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L47-L64)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L47-L60)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L47-L61)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L16-L70)

### Authentication Header Management
- Authentication token injection is currently a placeholder in the request interceptor.
- Recommended approach: Retrieve token from secure storage during onRequest, attach Authorization header, and refresh tokens as needed.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L23-L37)

### API Client Configuration Examples
- Base URL and headers are centralized in DioClient.
- Endpoints are centralized in ApiEndpoints.
- Timeouts are centralized in AppConstants.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L8-L21)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4-L17)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)

### Request/Response Transformation
- Remote data sources perform JSON parsing and map to domain models.
- Example transformations:
  - Login response parsed into UserModel.
  - Lists of posts/products parsed into lists of models.

**Section sources**
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L43-L44)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L39-L40)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L39-L40)

### Security Considerations
- Prefer HTTPS endpoints (baseUrl is configured to use HTTPS).
- Store sensitive keys (e.g., tokenKey) securely; avoid embedding secrets in code.
- Attach Authorization headers only over secure channels.
- Validate and sanitize inputs to prevent injection attacks.

**Section sources**
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L4)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L10)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L16-L19)

### Debugging Techniques
- LogInterceptor is enabled to log requests, request bodies, response bodies, and errors.
- Use structured logging and error codes for easier diagnosis.

**Section sources**
- [dio_client.dart](file://lib/core/network/dio_client.dart#L39-L49)

## Dependency Analysis
- External dependencies:
  - dio for HTTP client capabilities.
  - connectivity_plus for network connectivity detection.
- Internal dependencies:
  - Remote data sources depend on DioClient and NetworkInfo.
  - DioClient depends on ApiEndpoints and AppConstants.
  - Remote data sources depend on Exceptions and Failures for error modeling.

```mermaid
graph LR
P["pubspec.yaml deps"] --> DIO["dio"]
P --> CONN["connectivity_plus"]
AR["AuthRemoteDataSourceImpl"] --> DC["DioClient"]
PRD["ProductRemoteDataSourceImpl"] --> DC
POS["PostRemoteDataSourceImpl"] --> DC
DC --> AE["ApiEndpoints"]
DC --> AC["AppConstants"]
AR --> NI["NetworkInfo"]
PRD --> NI
POS --> NI
AR --> EX["Exceptions"]
PRD --> EX
POS --> EX
AR --> FL["Failures"]
PRD --> FL
POS --> FL
```

**Diagram sources**
- [pubspec.yaml](file://pubspec.yaml#L44-L49)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L18)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L20)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L20)
- [dio_client.dart](file://lib/core/network/dio_client.dart#L1-L6)
- [api_endpoints.dart](file://lib/core/constants/api_endpoints.dart#L1-L18)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L1-L24)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml#L44-L49)

## Performance Considerations
- Tune timeouts to balance responsiveness and reliability.
- Reuse a single Dio instance (already implemented) to benefit from connection pooling.
- Minimize payload sizes by requesting only required fields.
- Consider adding retry with exponential backoff at the application level if appropriate.
- Use caching strategies for frequently accessed data.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Connectivity issues:
  - Verify isConnected logic and ensure checkConnection is called before requests.
  - Inspect thrown NetworkException for actionable messages.
- Timeouts:
  - Adjust AppConstants timeouts if requests consistently fail under latency.
- Unexpected errors:
  - Inspect DioException types and map them to NetworkException or ServerException accordingly.
  - Review LogInterceptor logs for request/response details.

**Section sources**
- [network_info.dart](file://lib/core/network/network_info.dart#L14-L28)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L25-L32)
- [app_constants.dart](file://lib/core/constants/app_constants.dart#L16-L18)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L51-L64)

## Conclusion
The network configuration establishes a clean separation between HTTP transport, connectivity checks, and data source orchestration. DioClient centralizes HTTP setup and logging, while NetworkInfo provides robust offline detection. Remote data sources consistently handle errors and transform responses into domain models. Extending the system involves implementing authentication token injection, adding retry policies, and refining error categorization as needed.