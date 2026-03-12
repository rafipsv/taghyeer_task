# Data Layer

<cite>
**Referenced Files in This Document**
- [lib/main.dart](file://lib/main.dart)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [lib/domain/usecases/get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart)
- [lib/app/bindings/product_binding.dart](file://lib/app/bindings/product_binding.dart)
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
This document explains the Data Layer responsible for data access and persistence. It covers repository implementations, data source abstractions, and model-to-entity mapping that connect business logic with external data sources. The layer coordinates remote and local data sources via repository patterns, transforms raw data into domain entities, and centralizes error handling and failure translation. It also documents how the data layer maintains a clean separation from business logic concerns.

## Project Structure
The Data Layer is organized by feature with clear separation of concerns:
- Datasources: Remote and local data access interfaces and implementations
- Models: Serializable DTOs that extend domain entities
- Repositories: Feature-specific repository implementations that orchestrate data sources
- Domain: Entities and repository interfaces consumed by business logic
- Core: Shared infrastructure for networking, errors, utilities, and constants

```mermaid
graph TB
subgraph "Domain"
DEU["domain/entities/user.dart"]
DEP["domain/entities/post.dart"]
DEPR["domain/entities/product.dart"]
DRU["domain/repositories/auth_repository.dart"]
DRP["domain/repositories/post_repository.dart"]
DRPR["domain/repositories/product_repository.dart"]
end
subgraph "Data"
DMU["data/models/user_model.dart"]
DMP["data/models/post_model.dart"]
DMPR["data/models/product_model.dart"]
DSAR["data/datasources/auth_remote_datasource.dart"]
DSAL["data/datasources/auth_local_datasource.dart"]
DSP["data/datasources/post_remote_datasource.dart"]
DSPR["data/datasources/product_remote_datasource.dart"]
RIMU["data/repositories/auth_repository_impl.dart"]
RIMP["data/repositories/post_repository_impl.dart"]
RIMPR["data/repositories/product_repository_impl.dart"]
end
subgraph "Core"
CE["core/errors/exceptions.dart"]
CF["core/errors/failures.dart"]
NC["core/network/network_info.dart"]
DC["core/network/dio_client.dart"]
AC["core/constants/app_constants.dart"]
AE["core/constants/api_endpoints.dart"]
AU["core/utils/app_utils.dart"]
end
RIMU --> DSAR
RIMU --> DSAL
RIMP --> DSP
RIMPR --> DSPR
DMU --> DEU
DMP --> DEP
DMPR --> DEPR
DRU --> RIMU
DRP --> RIMP
DRPR --> RIMPR
DSAR --> DC
DSP --> DC
DSPR --> DC
DSAR --> NC
DSP --> NC
DSPR --> NC
DC --> AE
DC --> AC
RIMU --> CE
RIMP --> CE
RIMPR --> CE
RIMU --> CF
RIMP --> CF
RIMPR --> CF
AU --> CF
```

**Diagram sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L43)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [lib/core/constants/app_constants.dart](file://lib/core/constants/app_constants.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

**Section sources**
- [lib/main.dart](file://lib/main.dart#L1-L54)

## Core Components
- Data Source Interfaces and Implementations
  - Remote data sources define typed contracts for fetching data from APIs and encapsulate networking logic and error mapping.
  - Local data sources define contracts for caching and retrieving data locally (e.g., tokens and user profiles).
- Models
  - Serializable DTOs that extend domain entities and provide JSON serialization/deserialization and entity conversion helpers.
- Repositories
  - Implement feature-specific repository interfaces and orchestrate remote/local data sources, transforming models to entities and handling exceptions.
- Domain Entities and Repository Interfaces
  - Define the stable contract for business logic, ensuring the data layer remains decoupled from external concerns.
- Core Infrastructure
  - Networking client, connectivity checks, error types, failure types, and utilities for translating exceptions to failures.

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L43)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)
- [lib/domain/repositories/auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [lib/domain/repositories/post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [lib/domain/repositories/product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

## Architecture Overview
The Data Layer follows a layered pattern:
- Business logic invokes domain repository interfaces.
- Repository implementations coordinate remote and local data sources.
- Remote data sources use a shared networking client and connectivity checker.
- Models serialize/deserialize API responses and convert to/from domain entities.
- Errors are normalized into domain failures via utilities.

```mermaid
sequenceDiagram
participant BL as "Business Logic"
participant Repo as "Feature Repository"
participant RDS as "Remote DataSource"
participant Net as "DioClient/NetworkInfo"
participant Model as "Model"
participant Entity as "Domain Entity"
BL->>Repo : "Call repository method"
Repo->>RDS : "Invoke remote operation"
RDS->>Net : "checkConnection()"
RDS->>Net : "HTTP request"
Net-->>RDS : "Response or error"
RDS->>Model : "Parse JSON to Model"
Model-->>Repo : "List<Model> or Model"
Repo->>Entity : "Map Model(s) to Entity(s)"
Repo-->>BL : "Either<Failure, T>"
```

**Diagram sources**
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)

## Detailed Component Analysis

### Authentication Data Layer
- Remote authentication data source
  - Handles login via HTTP POST, validates response, throws typed exceptions on failure, and returns a model on success.
- Local authentication data source
  - Manages cached user and token using persistent storage, exposes helpers to check login state and retrieve tokens.
- Authentication repository
  - Coordinates remote login and local caching, translates exceptions to failures, and exposes cached user retrieval and logout.

```mermaid
classDiagram
class AuthRemoteDataSource {
+login(username, password) UserModel
}
class AuthRemoteDataSourceImpl {
-_dio
-_networkInfo
+login(username, password) UserModel
}
class AuthLocalDataSource {
+getCachedUser() UserModel
+cacheUser(user) void
+clearCachedUser() void
+isLoggedIn() bool
+getToken() String?
}
class AuthLocalDataSourceImpl {
-_storage
+getCachedUser() UserModel
+cacheUser(user) void
+clearCachedUser() void
+isLoggedIn() bool
+getToken() String?
}
class AuthRepository {
+login(username, password) User
+getCachedUser() User
+cacheUser(user) void
+logout() void
+isLoggedIn() bool
}
class AuthRepositoryImpl {
-_remoteDataSource
-_localDataSource
+login(username, password) User
+getCachedUser() User
+cacheUser(user) void
+logout() void
+isLoggedIn() bool
}
class UserModel {
+fromJson(json) UserModel
+toJson() Map
+fromEntity(user) UserModel
}
class User {
+id : int
+username : string
+email : string
+firstName : string
+lastName : string
+gender : string
+image : string
+token : string?
+refreshToken : string?
}
AuthRemoteDataSource <|.. AuthRemoteDataSourceImpl
AuthLocalDataSource <|.. AuthLocalDataSourceImpl
AuthRepository <|.. AuthRepositoryImpl
AuthRemoteDataSourceImpl --> AuthRepositoryImpl : "used by"
AuthLocalDataSourceImpl --> AuthRepositoryImpl : "used by"
UserModel --|> User
```

**Diagram sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

**Section sources**
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Posts Data Layer
- Remote posts data source
  - Fetches paginated posts and single post by ID, validates response, parses JSON to models, and throws typed exceptions on failure.
- Posts repository
  - Delegates to remote data source and returns Either<Failure, List<Post>> or Either<Failure, Post>.

```mermaid
sequenceDiagram
participant BL as "Business Logic"
participant Repo as "PostRepositoryImpl"
participant RDS as "PostRemoteDataSourceImpl"
participant Net as "NetworkInfo/DioClient"
participant Model as "PostModel"
participant Entity as "Post"
BL->>Repo : "getPosts(limit, skip)"
Repo->>RDS : "getPosts(limit, skip)"
RDS->>Net : "checkConnection()"
RDS->>Net : "GET /posts"
Net-->>RDS : "Response"
RDS->>Model : "map List<dynamic> to List<PostModel>"
Model-->>Repo : "List<PostModel>"
Repo-->>BL : "Right(List<Post>)"
BL->>Repo : "getPostById(id)"
Repo->>RDS : "getPostById(id)"
RDS->>Net : "checkConnection()"
RDS->>Net : "GET /posts/{id}"
Net-->>RDS : "Response"
RDS->>Model : "PostModel.fromJson"
Model-->>Repo : "PostModel"
Repo-->>BL : "Right(Post)"
```

**Diagram sources**
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)

**Section sources**
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)

### Products Data Layer
- Remote products data source
  - Fetches paginated products and single product by ID, validates response, parses JSON to models, and throws typed exceptions on failure.
- Products repository
  - Delegates to remote data source and returns Either<Failure, List<Product>> or Either<Failure, Product>.

```mermaid
sequenceDiagram
participant BL as "Business Logic"
participant Repo as "ProductRepositoryImpl"
participant RDS as "ProductRemoteDataSourceImpl"
participant Net as "NetworkInfo/DioClient"
participant Model as "ProductModel"
participant Entity as "Product"
BL->>Repo : "getProducts(limit, skip)"
Repo->>RDS : "getProducts(limit, skip)"
RDS->>Net : "checkConnection()"
RDS->>Net : "GET /products"
Net-->>RDS : "Response"
RDS->>Model : "map List<dynamic> to List<ProductModel>"
Model-->>Repo : "List<ProductModel>"
Repo-->>BL : "Right(List<Product>)"
BL->>Repo : "getProductById(id)"
Repo->>RDS : "getProductById(id)"
RDS->>Net : "checkConnection()"
RDS->>Net : "GET /products/{id}"
Net-->>RDS : "Response"
RDS->>Model : "ProductModel.fromJson"
Model-->>Repo : "ProductModel"
Repo-->>BL : "Right(Product)"
```

**Diagram sources**
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L43)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)

**Section sources**
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L43)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)

### Model-to-Entity Mapping
- Models extend domain entities and provide:
  - fromJson: constructs a model from JSON
  - toJson: serializes a model to JSON
  - fromEntity: converts a domain entity to a model (useful for caching)
- Repositories transform models returned by data sources into domain entities before returning to business logic.

```mermaid
classDiagram
class PostModel {
+fromJson(json) PostModel
+toJson() Map
+fromEntity(post) PostModel
}
class UserModel {
+fromJson(json) UserModel
+toJson() Map
+fromEntity(user) UserModel
}
class ProductModel {
+fromJson(json) ProductModel
+toJson() Map
+fromEntity(product) ProductModel
}
class Post
class User
class Product
PostModel --|> Post
UserModel --|> User
ProductModel --|> Product
```

**Diagram sources**
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)

**Section sources**
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)

### Error Handling and Failure Translation
- Typed exceptions represent network, server, cache, unauthorized, not-found, timeout, and validation errors.
- Failures mirror exceptions at the domain level for business logic consumption.
- Utilities translate exceptions to failures consistently across repositories.

```mermaid
flowchart TD
Start(["Exception thrown"]) --> Type{"Which exception?"}
Type --> |NetworkException| NF["Create NetworkFailure"]
Type --> |ServerException| SF["Create ServerFailure"]
Type --> |CacheException| CF["Create CacheFailure"]
Type --> |UnauthorizedException| UF["Create UnauthorizedFailure"]
Type --> |NotFoundException| NFF["Create NotFoundFailure"]
Type --> |TimeoutException| TF["Create TimeoutFailure"]
Type --> |ValidationException| VF["Create ValidationFailure"]
Type --> |Other| UFall["Create UnknownFailure"]
NF --> End(["Return Left(Failure)"])
SF --> End
CF --> End
UF --> End
NFF --> End
TF --> End
VF --> End
UFall --> End
```

**Diagram sources**
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

**Section sources**
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

## Dependency Analysis
- Repositories depend on domain repository interfaces and concrete data sources.
- Data sources depend on the networking client and connectivity checker.
- Models depend on domain entities and are used by repositories to produce domain entities.
- Business logic depends only on domain repository interfaces, maintaining separation from data sources.

```mermaid
graph LR
BL["Business Logic"] --> DR["Domain Repositories"]
DR --> RIMU["AuthRepositoryImpl"]
DR --> RIMP["PostRepositoryImpl"]
DR --> RIMPR["ProductRepositoryImpl"]
RIMU --> DSAR["AuthRemoteDataSourceImpl"]
RIMU --> DSAL["AuthLocalDataSourceImpl"]
RIMP --> DSP["PostRemoteDataSourceImpl"]
RIMPR --> DSPR["ProductRemoteDataSourceImpl"]
DSAR --> DC["DioClient"]
DSP --> DC
DSPR --> DC
DSAR --> NC["NetworkInfoImpl"]
DSP --> NC
DSPR --> NC
RIMU --> CF["Failures"]
RIMP --> CF
RIMPR --> CF
CF --> AU["AppUtils"]
```

**Diagram sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L43)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L43)
- [lib/data/datasources/auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart#L1-L67)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

## Performance Considerations
- Centralized networking client with timeouts and interceptors reduces duplication and improves observability.
- Connectivity checks prevent unnecessary network calls when offline.
- Model parsing is straightforward and avoids heavy transformations; keep JSON parsing minimal to reduce overhead.
- Consider adding caching strategies at the repository level for repeated reads of frequently accessed data.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Network connectivity issues
  - Verify connectivity checks and ensure the device is online before making requests.
- HTTP errors
  - Inspect response status codes and messages; ensure endpoints and query parameters are correct.
- Parsing errors
  - Confirm JSON keys match model field names and handle optional fields gracefully.
- Authentication failures
  - Validate credentials and token handling; ensure cached user and token are cleared on logout.
- Unknown errors
  - Use the centralized failure translation to capture unexpected errors and log them for diagnostics.

**Section sources**
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart#L1-L30)
- [lib/core/network/dio_client.dart](file://lib/core/network/dio_client.dart#L1-L132)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)

## Conclusion
The Data Layer cleanly separates business logic from external data sources by:
- Defining stable domain entities and repository interfaces
- Implementing repositories that orchestrate remote and local data sources
- Providing robust error handling and failure translation
- Using models to encapsulate serialization and entity mapping
This design ensures maintainability, testability, and scalability while keeping business logic free from data access concerns.