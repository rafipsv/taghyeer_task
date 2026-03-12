# Data Layer Architecture

<cite>
**Referenced Files in This Document**
- [lib/main.dart](file://lib/main.dart)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)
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
This document explains the Data Layer Architecture of the project, focusing on the repository pattern, data source abstractions, and model mapping strategies. It also documents remote and local data source coordination, HTTP client configuration with Dio, network connectivity monitoring, caching strategies, offline support mechanisms, and data synchronization patterns. Examples of repository implementations, data source interfaces, and model transformations are included, along with error handling, performance optimization, and validation strategies.

## Project Structure
The data layer follows a clean separation of concerns:
- Domain layer defines entities and repository interfaces.
- Data layer implements repository interfaces and provides remote/local data sources.
- Models encapsulate JSON serialization/deserialization and entity-to-model conversions.

```mermaid
graph TB
subgraph "Domain"
DRepoU["AuthRepository"]
DRepoP["PostRepository"]
DRepoPr["ProductRepository"]
EUser["User"]
EPost["Post"]
EProduct["Product"]
end
subgraph "Data"
RImplU["AuthRepositoryImpl"]
RImplP["PostRepositoryImpl"]
RImplPr["ProductRepositoryImpl"]
subgraph "Remote"
RDSU["AuthRemoteDataSourceImpl"]
RDSP["PostRemoteDataSourceImpl"]
RDSPR["ProductRemoteDataSourceImpl"]
Dio["Dio HTTP Client"]
Net["NetworkInfo"]
end
subgraph "Local"
LDSU["AuthLocalDataSourceImpl"]
Storage["GetStorage"]
end
MUser["UserModel"]
MPost["PostModel"]
MProduct["ProductModel"]
end
DRepoU --> RImplU
DRepoP --> RImplP
DRepoPr --> RImplPr
RImplU --> RDSU
RImplU --> LDSU
RImplP --> RDSP
RImplPr --> RDSPR
RDSU --> Dio
RDSU --> Net
LDSU --> Storage
MUser --> EUser
MPost --> EPost
MProduct --> EProduct
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)

**Section sources**
- [lib/main.dart](file://lib/main.dart#L1-L54)

## Core Components
- Domain Entities: Immutable value objects representing business data.
- Domain Repositories: Abstract interfaces defining data operations contracts.
- Data Repositories: Concrete implementations orchestrating remote and local data sources.
- Remote Data Sources: HTTP clients using Dio, with network connectivity checks and robust error mapping.
- Local Data Sources: Persistent caching via GetStorage for user credentials and tokens.
- Models: Serializable DTOs implementing entity-to-model conversion factories.

Key responsibilities:
- Repository implementations centralize control flow and error handling.
- Remote data sources handle HTTP requests, status checks, and exception translation.
- Local data sources manage caching and retrieval of user session data.
- Models encapsulate JSON mapping and entity transformations.

**Section sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)

## Architecture Overview
The Data Layer adheres to the repository pattern:
- Domain repositories define method contracts.
- Data repositories implement methods by delegating to remote data sources and optionally local data sources.
- Remote data sources encapsulate HTTP logic and network checks.
- Local data sources provide caching and offline capabilities.
- Models transform raw JSON into domain entities and vice versa.

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSourceImpl"
participant Local as "AuthLocalDataSourceImpl"
participant Dio as "Dio"
participant Net as "NetworkInfo"
participant Store as "GetStorage"
Caller->>Repo : login(username, password)
Repo->>Remote : login(username, password)
Remote->>Net : checkConnection()
Remote->>Dio : POST /login
Dio-->>Remote : response
Remote-->>Repo : UserModel
Repo->>Local : cacheUser(UserModel)
Local->>Store : write(userJson, token)
Store-->>Local : ok
Local-->>Repo : void
Repo-->>Caller : Either<Failure, User>
```

**Diagram sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L20-L65)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L37-L43)

## Detailed Component Analysis

### Authentication Repository Implementation
- Coordinates login by calling remote data source and caching the result locally.
- Provides cached user retrieval, explicit caching, logout, and logged-in status checks.
- Centralizes error handling using Either<Failure, T> and converts exceptions to domain failures.

```mermaid
classDiagram
class AuthRepository {
<<interface>>
+login(username, password) Future~Either<Failure, User>~
+getCachedUser() Future~Either<Failure, User>~
+cacheUser(user) Future~Either<Failure, void>~
+logout() Future~Either<Failure, void>~
+isLoggedIn() Future~Either<Failure, bool>~
}
class AuthRepositoryImpl {
-_remoteDataSource : AuthRemoteDataSource
-_localDataSource : AuthLocalDataSource
+login(...)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class AuthRemoteDataSource {
<<interface>>
+login(username, password) Future~UserModel~
}
class AuthRemoteDataSourceImpl {
-_dio : Dio
-_networkInfo : NetworkInfo
+login(...)
}
class AuthLocalDataSource {
<<interface>>
+getCachedUser() Future~UserModel~
+cacheUser(user) Future~void~
+clearCachedUser() Future~void~
+isLoggedIn() Future~bool~
+getToken() Future~String?~
}
class AuthLocalDataSourceImpl {
-_storage : GetStorage
+getCachedUser()
+cacheUser(user)
+clearCachedUser()
+isLoggedIn()
+getToken()
}
class UserModel {
+fromJson(json) UserModel
+toJson() Map
+fromEntity(user) UserModel
}
AuthRepository <|.. AuthRepositoryImpl
AuthRepositoryImpl --> AuthRemoteDataSource
AuthRepositoryImpl --> AuthLocalDataSource
AuthRemoteDataSource <|.. AuthRemoteDataSourceImpl
AuthLocalDataSource <|.. AuthLocalDataSourceImpl
UserModel <|-- User
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L7-L18)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L8-L23)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L3-L57)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L83)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L3-L57)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Posts Repository Implementation
- Fetches paginated posts and single post by ID from remote data source.
- Returns Either<Failure, T> to propagate errors consistently.

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant Repo as "PostRepositoryImpl"
participant Remote as "PostRemoteDataSourceImpl"
participant Dio as "Dio"
participant Net as "NetworkInfo"
Caller->>Repo : getPosts(limit, skip)
Repo->>Remote : getPosts(limit, skip)
Remote->>Net : checkConnection()
Remote->>Dio : GET /posts?limit&skip
Dio-->>Remote : response
Remote-->>Repo : List<PostModel>
Repo-->>Caller : Either<Failure, List<Post>>
Caller->>Repo : getPostById(id)
Repo->>Remote : getPostById(id)
Remote->>Net : checkConnection()
Remote->>Dio : GET /posts/{id}
Dio-->>Remote : response
Remote-->>Repo : PostModel
Repo-->>Caller : Either<Failure, Post>
```

**Diagram sources**
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L9-L43)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L16-L93)

**Section sources**
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L9-L43)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L16-L93)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L3-L45)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)

### Products Repository Implementation
- Fetches paginated products and single product by ID from remote data source.

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant Repo as "ProductRepositoryImpl"
participant Remote as "ProductRemoteDataSourceImpl"
participant Dio as "Dio"
participant Net as "NetworkInfo"
Caller->>Repo : getProducts(limit, skip)
Repo->>Remote : getProducts(limit, skip)
Remote->>Net : checkConnection()
Remote->>Dio : GET /products?limit&skip
Dio-->>Remote : response
Remote-->>Repo : List<ProductModel>
Repo-->>Caller : Either<Failure, List<Product>>
Caller->>Repo : getProductById(id)
Repo->>Remote : getProductById(id)
Remote->>Net : checkConnection()
Remote->>Dio : GET /products/{id}
Dio-->>Remote : response
Remote-->>Repo : ProductModel
Repo-->>Caller : Either<Failure, Product>
```

**Diagram sources**
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L9-L43)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L16-L93)

**Section sources**
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L9-L43)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L16-L93)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L3-L65)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)

### Model Mapping Strategies
- Each model extends its domain entity and provides:
  - fromJson(json): constructs model from serialized data.
  - toJson(): serializes model to JSON map.
  - fromEntity(entity): converts domain entity to model for persistence or caching.
- This ensures type safety and consistent transformation across layers.

```mermaid
classDiagram
class User {
+int id
+String username
+String email
+String firstName
+String lastName
+String gender
+String image
+String? token
+String? refreshToken
}
class UserModel {
+fromJson(json) UserModel
+toJson() Map
+fromEntity(user) UserModel
}
class Post {
+int id
+String title
+String body
+String[] tags
+int userId
+int reactions
}
class PostModel {
+fromJson(json) PostModel
+toJson() Map
+fromEntity(post) PostModel
}
class Product {
+int id
+String title
+String description
+String category
+double price
+double discountPercentage
+double rating
+int stock
+String[] tags
+String thumbnail
+String[] images
}
class ProductModel {
+fromJson(json) ProductModel
+toJson() Map
+fromEntity(product) ProductModel
}
UserModel <|-- User
PostModel <|-- Post
ProductModel <|-- Product
```

**Diagram sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L3-L57)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L3-L45)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L3-L65)

**Section sources**
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L16-L56)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L13-L44)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L18-L64)

### Remote Data Source Coordination
- Each remote data source:
  - Accepts Dio and NetworkInfo dependencies.
  - Performs connectivity checks before issuing requests.
  - Maps Dio exceptions to domain-specific exceptions.
  - Parses JSON responses into models and returns typed lists or single items.

```mermaid
flowchart TD
Start(["Remote Method Entry"]) --> CheckNet["Check Network Connectivity"]
CheckNet --> Request["Perform HTTP Request via Dio"]
Request --> Status{"HTTP Status OK?"}
Status --> |Yes| Parse["Parse JSON to Model(s)"]
Status --> |No| ThrowServer["Throw ServerException"]
Parse --> ReturnOk["Return Model(s)"]
ThrowServer --> CatchDio["Catch DioException"]
CatchDio --> ConnErr{"Connection Error/Timeout?"}
ConnErr --> |Yes| ThrowNet["Throw NetworkException"]
ConnErr --> |No| ThrowServer2["Throw ServerException"]
ThrowNet --> End(["Exit"])
ThrowServer2 --> End
ReturnOk --> End
```

**Diagram sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L24-L65)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L26-L60)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L26-L60)

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L66)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L16-L93)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L16-L93)

### Local Data Source Coordination
- Caches user data and token using GetStorage.
- Retrieves cached user, clears cache on logout, and exposes logged-in status.
- Throws CacheException when no cached user exists.

```mermaid
flowchart TD
Start(["Cache Operation"]) --> Read["Read Cached User JSON"]
Read --> HasData{"User JSON Exists?"}
HasData --> |Yes| Decode["Decode JSON to Map"]
Decode --> ToModel["Construct UserModel"]
HasData --> |No| ThrowCache["Throw CacheException"]
ToModel --> SaveUser["Write User JSON"]
SaveUser --> TokenCheck{"Has Token?"}
TokenCheck --> |Yes| SaveToken["Write Token"]
TokenCheck --> |No| SkipToken["Skip Token Write"]
SaveToken --> Done(["Done"])
SkipToken --> Done
ThrowCache --> Done
```

**Diagram sources**
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L43)

**Section sources**
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L61)

## Dependency Analysis
- Repositories depend on domain interfaces and concrete data sources.
- Remote data sources depend on Dio and NetworkInfo.
- Local data sources depend on GetStorage.
- Models depend on domain entities and provide conversion factories.

```mermaid
graph LR
DAuth["AuthRepository"] --> RAuth["AuthRepositoryImpl"]
RAuth --> RDSAuth["AuthRemoteDataSource"]
RAuth --> LDSAuth["AuthLocalDataSource"]
RDSAuth --> Dio["Dio"]
RDSAuth --> Net["NetworkInfo"]
LDSAuth --> Storage["GetStorage"]
DPost["PostRepository"] --> RPost["PostRepositoryImpl"]
RPost --> RDSP["PostRemoteDataSource"]
RDSP --> Dio
RDSP --> Net
DProduct["ProductRepository"] --> RProduct["ProductRepositoryImpl"]
RProduct --> RDSPR["ProductRemoteDataSource"]
RDSPR --> Dio
RDSPR --> Net
```

**Diagram sources**
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L14-L18)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L20-L23)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L9-L12)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L16-L20)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L9-L12)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L16-L20)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L11-L15)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L9-L12)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L9-L12)

## Performance Considerations
- Minimize network calls by leveraging local caching for user sessions.
- Use pagination parameters (limit/skip) to reduce payload sizes.
- Prefer lightweight models and avoid unnecessary deep copies.
- Cache frequently accessed user data and tokens to enable instant login flows.
- Keep JSON parsing minimal and delegate to model factories.

## Troubleshooting Guide
Common issues and resolutions:
- Network connectivity errors: Remote data sources throw NetworkException for connection errors or timeouts; ensure NetworkInfo.checkConnection is invoked before requests.
- Server errors: Non-200 responses raise ServerException with status and message; inspect response data for details.
- Cache misses: getCachedUser throws CacheException when no user is present; guard with isLoggedIn before attempting retrieval.
- Serialization mismatches: Verify model fromJson keys match server responses; add defensive defaults in models.

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L46-L64)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L42-L59)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L42-L59)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L32-L33)

## Conclusion
The Data Layer employs a clean repository pattern with clear boundaries between domain, data, and models. Remote data sources integrate Dio and network checks, while local data sources provide resilient caching via GetStorage. The model mapping strategy ensures consistent transformations and type safety. Error handling is centralized through Either<Failure, T>, and the architecture supports offline readiness and efficient data synchronization.