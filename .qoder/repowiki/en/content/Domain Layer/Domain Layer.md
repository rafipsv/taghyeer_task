# Domain Layer

<cite>
**Referenced Files in This Document**
- [post.dart](file://lib/domain/entities/post.dart)
- [product.dart](file://lib/domain/entities/product.dart)
- [user.dart](file://lib/domain/entities/user.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)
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
This document explains the Domain Layer implementation of the application with a focus on Domain-Driven Design (DDD) principles. It covers business entities, use case orchestrations, repository abstractions, and the separation of business logic from external concerns. The layer encapsulates core business rules, enforces validations, and orchestrates interactions between entities and repositories without leaking infrastructure details into the domain.

## Project Structure
The Domain Layer is organized around three pillars:
- Entities: Immutable business objects with identity and behavior.
- Use Cases: Application-specific workflows that orchestrate domain actions.
- Repositories: Abstractions over data access, enabling decoupling from persistence and network layers.

```mermaid
graph TB
subgraph "Domain Layer"
E1["Post Entity"]
E2["Product Entity"]
E3["User Entity"]
U1["GetPostsUseCase"]
U2["GetProductsUseCase"]
U3["LoginUseCase"]
R1["PostRepository"]
R2["ProductRepository"]
R3["AuthRepository"]
end
subgraph "Data Layer"
D1["PostRepositoryImpl"]
D2["ProductRepositoryImpl"]
D3["AuthRepositoryImpl"]
DS1["PostRemoteDatasource"]
DS2["ProductRemoteDatasource"]
DS3["AuthRemoteDatasource"]
DS4["AuthLocalDatasource"]
end
U1 --> R1
U2 --> R2
U3 --> R3
R1 <..> D1
R2 <..> D2
R3 <..> D3
D1 --> DS1
D2 --> DS2
D3 --> DS3
D3 --> DS4
```

**Diagram sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

## Core Components
- Entities represent business concepts with identity and behavior:
  - Post: immutable post with metadata and reactions.
  - Product: immutable product with pricing, discount calculation, and inventory.
  - User: immutable user profile with derived full name and optional tokens.
- Use Cases encapsulate application-specific workflows:
  - GetPostsUseCase and GetPostByIdUseCase: fetch posts via PostRepository.
  - GetProductsUseCase and GetProductByIdUseCase: fetch products via ProductRepository.
  - LoginUseCase: authenticate and cache user via AuthRepository.
- Repositories define the contract for data access:
  - PostRepository: list and fetch posts.
  - ProductRepository: list and fetch products.
  - AuthRepository: login, cache, retrieve, logout, and session checks.

These components enforce business rules at the domain level and keep infrastructure concerns out of the domain.

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)

## Architecture Overview
The Domain Layer sits at the center of the Clean/DDD architecture. Use Cases orchestrate domain actions, Entities encapsulate business state and behavior, and Repositories abstract data access. The Data Layer implements repository contracts using remote and local data sources.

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
class User {
+int id
+String username
+String email
+String firstName
+String lastName
+String gender
+String image
+String token
+String refreshToken
+fullName
+copyWith(...)
}
class PostRepository {
<<abstract>>
+getPosts(limit, skip)
+getPostById(id)
}
class ProductRepository {
<<abstract>>
+getProducts(limit, skip)
+getProductById(id)
}
class AuthRepository {
<<abstract>>
+login(username, password)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class GetPostsUseCase {
-PostRepository _repository
+call(limit, skip)
}
class GetProductsUseCase {
-ProductRepository _repository
+call(limit, skip)
}
class LoginUseCase {
-AuthRepository _repository
+call(username, password)
}
GetPostsUseCase --> PostRepository : "uses"
GetProductsUseCase --> ProductRepository : "uses"
LoginUseCase --> AuthRepository : "uses"
PostRepository <|.. Post : "returns"
ProductRepository <|.. Product : "returns"
AuthRepository <|.. User : "returns"
```

**Diagram sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

## Detailed Component Analysis

### Entities
- Post: Immutable with identity and metadata; supports safe updates via copyWith.
- Product: Immutable with pricing and discount computation; supports safe updates via copyWith.
- User: Immutable profile with derived full name; supports safe updates via copyWith.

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
class User {
+int id
+String username
+String email
+String firstName
+String lastName
+String gender
+String image
+String token
+String refreshToken
+fullName
+copyWith(...)
}
```

**Diagram sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Use Cases
- Orchestration: Each use case depends on a single repository interface, ensuring focused responsibilities.
- Error Handling: Returns Either<Failure, T>, allowing callers to handle success and failure uniformly.
- Examples:
  - GetPostsUseCase: delegates to PostRepository.getPosts.
  - GetProductsUseCase: delegates to ProductRepository.getProducts.
  - LoginUseCase: delegates to AuthRepository.login.

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant UC as "LoginUseCase"
participant Repo as "AuthRepository"
Caller->>UC : "call(username, password)"
UC->>Repo : "login(username, password)"
Repo-->>UC : "Either<Failure, User>"
UC-->>Caller : "Either<Failure, User>"
```

**Diagram sources**
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)

**Section sources**
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

### Repository Interfaces
- PostRepository: defines listing and fetching posts.
- ProductRepository: defines listing and fetching products.
- AuthRepository: defines login, caching, retrieval, logout, and session checks.

```mermaid
classDiagram
class PostRepository {
<<abstract>>
+getPosts(limit, skip)
+getPostById(id)
}
class ProductRepository {
<<abstract>>
+getProducts(limit, skip)
+getProductById(id)
}
class AuthRepository {
<<abstract>>
+login(username, password)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
```

**Diagram sources**
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)

**Section sources**
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)

### Implementation Mapping (Data Layer)
- PostRepositoryImpl implements PostRepository using PostRemoteDatasource.
- ProductRepositoryImpl implements ProductRepository using ProductRemoteDatasource.
- AuthRepositoryImpl implements AuthRepository using AuthRemoteDatasource and AuthLocalDatasource.

```mermaid
classDiagram
class PostRepositoryImpl {
+getPosts(limit, skip)
+getPostById(id)
}
class ProductRepositoryImpl {
+getProducts(limit, skip)
+getProductById(id)
}
class AuthRepositoryImpl {
+login(username, password)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
PostRepository <|.. PostRepositoryImpl
ProductRepository <|.. ProductRepositoryImpl
AuthRepository <|.. AuthRepositoryImpl
```

**Diagram sources**
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)

**Section sources**
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)

### Business Rule Enforcement and Encapsulation
- Product.discountedPrice: encapsulates pricing logic within the entity.
- User.fullName: encapsulates derived property logic.
- Use cases enforce application workflows without embedding infrastructure logic.
- Repository interfaces prevent domain code from depending on HTTP clients, databases, or caches.

**Section sources**
- [product.dart](file://lib/domain/entities/product.dart#L28-L28)
- [user.dart](file://lib/domain/entities/user.dart#L24-L24)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L11-L16)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L11-L16)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L11-L16)

### Domain Events
- No explicit domain events are present in the current domain layer. Domain events would typically be modeled as immutable event objects published by entities or use cases to trigger cross-cutting concerns outside the domain boundary.

[No sources needed since this section does not analyze specific files]

## Dependency Analysis
- Cohesion: Each use case focuses on a single responsibility, increasing cohesion.
- Coupling: Low coupling to infrastructure via repository interfaces.
- External Dependencies: Dartz Either for error modeling; GetStorage for caching in the app bootstrap.
- No circular dependencies observed between domain and data layers.

```mermaid
graph LR
UC1["GetPostsUseCase"] --> PR["PostRepository"]
UC2["GetProductsUseCase"] --> PRR["ProductRepository"]
UC3["LoginUseCase"] --> AR["AuthRepository"]
PR --> PRI["PostRepositoryImpl"]
PRR --> PRI2["ProductRepositoryImpl"]
AR --> ARI["AuthRepositoryImpl"]
PRI --> PRDS["PostRemoteDatasource"]
PRI2 --> PRD2["ProductRemoteDatasource"]
ARI --> ARDS["AuthRemoteDatasource"]
ARI --> ALDS["AuthLocalDatasource"]
```

**Diagram sources**
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [post_remote_datasource.dart](file://lib/data/datasources/post_remote_datasource.dart)
- [product_remote_datasource.dart](file://lib/data/datasources/product_remote_datasource.dart)
- [auth_remote_datasource.dart](file://lib/data/datasources/auth_remote_datasource.dart)
- [auth_local_datasource.dart](file://lib/data/datasources/auth_local_datasource.dart)

**Section sources**
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)

## Performance Considerations
- Favor immutable entities to simplify concurrency and reduce defensive copying overhead.
- Keep use cases thin; delegate heavy work to repositories to maintain predictable performance boundaries.
- Use repository implementations to batch or cache data when appropriate, while preserving domain purity.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Error Modeling:
  - Domain-level failures: Failure subclasses model domain errors (e.g., ServerFailure, NetworkFailure, UnauthorizedFailure).
  - Infrastructure exceptions: AppException subclasses model transport-level errors (e.g., ServerException, NetworkException).
- Resolution Strategy:
  - Convert infrastructure exceptions to domain failures in repository implementations.
  - Propagate Either<Failure, T> up the call stack to enable centralized error handling.
- Example Flow:
  - Repository throws AppException -> mapped to Failure -> returned as Left via Either.

```mermaid
flowchart TD
Start(["Repository Operation"]) --> TryOp["Try Remote/Cached Call"]
TryOp --> Success{"Success?"}
Success --> |Yes| ReturnRight["Return Right(Entity)"]
Success --> |No| MapErr["Map to Failure subclass"]
MapErr --> ReturnLeft["Return Left(Failure)"]
```

**Diagram sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)

**Section sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L86)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L81)

## Conclusion
The Domain Layer cleanly separates business logic from external concerns, enforcing DDD principles through entities, use cases, and repository abstractions. Business rules are encapsulated within entities and enforced at the domain boundary, while repositories shield the domain from infrastructure details. This design improves maintainability, testability, and scalability by keeping the core business logic pure and focused.