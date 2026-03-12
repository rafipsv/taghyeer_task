# Data Models and Mapping

<cite>
**Referenced Files in This Document**
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart)
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [lib/core/constants/api_endpoints.dart](file://lib/core/constants/api_endpoints.dart)
- [lib/core/network/network_info.dart](file://lib/core/network/network_info.dart)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart)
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
This document explains the data models and entity mapping strategies used across the data layer. It focuses on how domain entities are represented as data models, how transformations occur between domain and data layers, and how repositories orchestrate mapping during persistence and retrieval. Special attention is given to the UserModel class, its relationship to the User domain entity, and the bidirectional mapping patterns used for JSON serialization/deserialization and persistence caching.

## Project Structure
The data layer follows a layered architecture:
- Domain layer defines immutable entities with value semantics and convenience methods.
- Data layer defines models that extend domain entities and provide serialization/deserialization and mapping helpers.
- Repositories coordinate between remote and local data sources, applying mapping transformations.
- Data sources handle network calls and storage operations, returning or accepting models.

```mermaid
graph TB
subgraph "Domain Layer"
D_User["User (entity)"]
D_Post["Post (entity)"]
D_Product["Product (entity)"]
end
subgraph "Data Layer"
M_User["UserModel (model)"]
M_Post["PostModel (model)"]
M_Product["ProductModel (model)"]
subgraph "Repositories"
R_Auth["AuthRepositoryImpl"]
R_Post["PostRepositoryImpl"]
R_Product["ProductRepositoryImpl"]
end
subgraph "Data Sources"
DS_Local["AuthLocalDataSourceImpl"]
DS_Remote_Post["PostRemoteDataSourceImpl"]
DS_Remote_Product["ProductRemoteDataSourceImpl"]
end
end
D_User --> M_User
D_Post --> M_Post
D_Product --> M_Product
R_Auth --> DS_Local
R_Auth --> DS_Remote_Post
R_Post --> DS_Remote_Post
R_Product --> DS_Remote_Product
```

**Diagram sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)

**Section sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)

## Core Components
This section documents the primary mapping patterns and model definitions used across the data layer.

- User domain entity and UserModel mapping
  - The User entity is immutable and exposes a computed full name property and a copyWith method for functional updates.
  - UserModel extends User and adds JSON serialization via toJson and deserialization via fromJson. It also provides fromEntity to convert a domain User to a UserModel for persistence.
  - Serialization/deserialization uses Map<String, dynamic> with explicit field mapping.
  - Mapping helper fromEntity ensures repositories can persist domain entities by transforming them into models suitable for storage.

- Post domain entity and PostModel mapping
  - PostModel mirrors Post and includes fromJson, toJson, and fromEntity.
  - Tags are mapped as List<String>, and numeric fields are cast appropriately during deserialization.

- Product domain entity and ProductModel mapping
  - ProductModel mirrors Product and includes fromJson, toJson, and fromEntity.
  - Numeric fields are cast to double during deserialization; tags and images are mapped as List<String>.

- Repository mapping responsibilities
  - AuthRepositoryImpl caches a User by converting it to UserModel using fromEntity before passing it to the local data source.
  - Remote data sources return models directly; repositories expose domain entities to callers.

- Local storage mapping
  - AuthLocalDataSourceImpl reads/writes JSON strings using UserModel.toJson and UserModel.fromJson.
  - Token is stored separately when present.

- Remote data sources mapping
  - PostRemoteDataSourceImpl and ProductRemoteDataSourceImpl parse API responses into lists of models using fromJson.
  - NetworkInfo is checked before requests; exceptions are thrown for connectivity and server errors.

**Section sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L48-L58)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L43)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L22-L61)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L22-L61)

## Architecture Overview
The mapping strategy enforces a strict separation between domain and data layers:
- Domain entities are immutable and free of serialization concerns.
- Data models extend entities to add mapping capabilities and maintain the same value semantics.
- Repositories orchestrate transformations and delegate to appropriate data sources.
- Data sources handle external interactions and return models.

```mermaid
sequenceDiagram
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSource"
participant Local as "AuthLocalDataSourceImpl"
Repo->>Remote : "login(username, password)"
Remote-->>Repo : "UserModel"
Repo->>Local : "cacheUser(UserModel)"
Local-->>Repo : "void"
Note over Repo,Local : "Caching persists UserModel.toJson() as JSON"
```

**Diagram sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)

## Detailed Component Analysis

### UserModel and User Entity Mapping
- Class structure
  - UserModel extends User and forwards constructor arguments to the superclass.
  - Provides fromJson to construct a model from a JSON map.
  - Provides toJson to serialize a model to a JSON map.
  - Provides fromEntity to transform a domain User into a UserModel.

- Mapping patterns
  - Bidirectional mapping: User -> UserModel (via fromEntity) and UserModel <-> JSON (via toJson/fromJson).
  - Immutability is preserved because both User and UserModel are constructed with required fields and no setters.

- Validation and defaults
  - fromJson assigns default values for missing keys to ensure robust parsing.
  - Optional fields (token, refreshToken) are nullable and handled accordingly.

- Persistence integration
  - AuthRepositoryImpl uses UserModel.fromEntity when caching a domain User.
  - AuthLocalDataSourceImpl writes JSON using UserModel.toJson and reads using UserModel.fromJson.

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
+fullName
+copyWith(...)
}
class UserModel {
+fromJson(json)
+toJson()
+fromEntity(user)
}
User <|-- UserModel : "extends"
```

**Diagram sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)

**Section sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L48-L58)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L43)

### PostModel and Post Entity Mapping
- Class structure
  - PostModel extends Post with required fields including tags as List<String>.
  - Provides fromJson, toJson, and fromEntity.

- Mapping patterns
  - Remote data sources return PostModel instances parsed from API responses.
  - Repositories expose Post to callers; no additional mapping is performed in PostRepositoryImpl.

```mermaid
classDiagram
class Post {
+int id
+String title
+String body
+String[] tags
+int userId
+int reactions
+copyWith(...)
}
class PostModel {
+fromJson(json)
+toJson()
+fromEntity(post)
}
Post <|-- PostModel : "extends"
```

**Diagram sources**
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)

**Section sources**
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L22-L61)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L14-L30)

### ProductModel and Product Entity Mapping
- Class structure
  - ProductModel extends Product with numeric fields cast to double during deserialization.
  - Provides fromJson, toJson, and fromEntity.

- Mapping patterns
  - Remote data sources return ProductModel instances parsed from API responses.
  - Repositories expose Product to callers; no additional mapping is performed in ProductRepositoryImpl.

```mermaid
classDiagram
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
+discountedPrice
+copyWith(...)
}
class ProductModel {
+fromJson(json)
+toJson()
+fromEntity(product)
}
Product <|-- ProductModel : "extends"
```

**Diagram sources**
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)

**Section sources**
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L22-L61)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L14-L30)

### Authentication Flow: Mapping During Login and Caching
- Login flow
  - Remote data source returns a UserModel upon successful authentication.
  - Repository caches the returned UserModel locally.
- Caching flow
  - When persisting a domain User, the repository converts it to UserModel via fromEntity before caching.
  - Local data source serializes the model to JSON and stores it.

```mermaid
sequenceDiagram
participant Repo as "AuthRepositoryImpl"
participant Remote as "AuthRemoteDataSource"
participant Local as "AuthLocalDataSourceImpl"
Repo->>Remote : "login(username, password)"
Remote-->>Repo : "UserModel"
Repo->>Local : "cacheUser(UserModel)"
Local-->>Repo : "void"
Repo->>Repo : "cacheUser(User user)"
Repo->>Repo : "UserModel.fromEntity(user)"
Repo->>Local : "cacheUser(UserModel)"
Local-->>Repo : "void"
```

**Diagram sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L48-L58)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L36-L43)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L17-L34)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L48-L58)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L43)

### Remote Data Sources: Parsing Responses to Models
- PostRemoteDataSourceImpl
  - Validates HTTP status and parses the posts array into a list of PostModel using fromJson.
  - Handles Dio exceptions and throws appropriate domain-specific exceptions.
- ProductRemoteDataSourceImpl
  - Similar pattern for products, parsing the products array into ProductModel instances.

```mermaid
flowchart TD
Start(["HTTP Request"]) --> Status["Check Status Code"]
Status --> Ok{"Status OK?"}
Ok --> |No| ThrowErr["Throw ServerException"]
Ok --> |Yes| Parse["Parse JSON Array"]
Parse --> MapModels["Map each item to Model.fromJson"]
MapModels --> Return["Return List<Model>"]
ThrowErr --> End(["End"])
Return --> End
```

**Diagram sources**
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L22-L61)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L22-L61)

**Section sources**
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L22-L61)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L22-L61)

## Dependency Analysis
The mapping dependencies form a clear pipeline:
- Domain entities define the canonical data structures.
- Data models extend entities and add mapping capabilities.
- Repositories depend on models for persistence and on domain entities for public APIs.
- Data sources depend on models for serialization and deserialization.

```mermaid
graph LR
D_User["domain/entities/user.dart"] --> M_User["data/models/user_model.dart"]
D_Post["domain/entities/post.dart"] --> M_Post["data/models/post_model.dart"]
D_Product["domain/entities/product.dart"] --> M_Product["data/models/product_model.dart"]
M_User --> R_Auth["data/repositories/auth_repository_impl.dart"]
M_Post --> R_Post["data/repositories/post_repository_impl.dart"]
M_Product --> R_Product["data/repositories/product_repository_impl.dart"]
R_Auth --> DS_Local["data/datasources/auth_local_datasource.dart"]
R_Post --> DS_Remote_Post["data/datasources/post_remote_datasource.dart"]
R_Product --> DS_Remote_Product["data/datasources/product_remote_datasource.dart"]
```

**Diagram sources**
- [lib/domain/entities/user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [lib/data/models/user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [lib/domain/entities/post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [lib/data/models/post_model.dart](file://lib/data/models/post_model.dart#L1-L46)
- [lib/domain/entities/product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [lib/data/models/product_model.dart](file://lib/data/models/product_model.dart#L1-L66)
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)

**Section sources**
- [lib/data/repositories/auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [lib/data/repositories/post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [lib/data/repositories/product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L1-L62)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L1-L94)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L1-L94)

## Performance Considerations
- Prefer mapping only when necessary: repositories should avoid redundant conversions by accepting models from data sources when domain entities are not required externally.
- Minimize allocations: reuse lists and maps when possible; leverage immutable copyWith methods to avoid deep cloning.
- Efficient serialization: keep JSON maps minimal and avoid unnecessary nested structures.
- Network parsing: batch parsing operations and handle large arrays efficiently in remote data sources.

## Troubleshooting Guide
Common issues and resolutions:
- Missing or malformed fields during deserialization
  - Symptom: Unexpected nulls or type mismatches.
  - Resolution: Ensure fromJson assigns safe defaults and validates required fields; confirm API responses match model schemas.
- Caching failures
  - Symptom: Unable to read cached user after login.
  - Resolution: Verify UserModel.toJson is called before writing and UserModel.fromJson is used for reading; check storage keys and token handling.
- Network errors
  - Symptom: Connectivity or server errors during fetch.
  - Resolution: Confirm NetworkInfo checks precede requests; inspect Dio exceptions and propagate domain-specific exceptions.

**Section sources**
- [lib/data/datasources/auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart#L25-L43)
- [lib/data/datasources/post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart#L47-L60)
- [lib/data/datasources/product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart#L47-L60)
- [lib/core/errors/exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L200)
- [lib/core/errors/failures.dart](file://lib/core/errors/failures.dart#L1-L200)
- [lib/core/utils/app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L200)

## Conclusion
The data layer employs a clean separation between domain and data through immutable entities and models that extend them. Serialization/deserialization and bidirectional mapping are consistently implemented via fromJson, toJson, and fromEntity helpers. Repositories orchestrate these mappings to ensure domain purity while enabling efficient persistence and network communication. This design supports maintainability, testability, and scalability across the application.