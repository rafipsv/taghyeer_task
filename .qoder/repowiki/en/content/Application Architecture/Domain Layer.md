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
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart)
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
This document explains the Domain Layer of the application, focusing on how it defines core business logic and rules independently of external frameworks and data sources. It covers:
- Entities that model business concepts
- Use cases that encapsulate business operations
- Repository interfaces that abstract data access
- How dependency inversion keeps the domain independent
- Practical patterns for extending the domain layer

## Project Structure
The Domain Layer resides under lib/domain and is composed of three primary areas:
- Entities: Immutable data carriers for business concepts
- Repositories: Abstract interfaces for data access contracts
- Use Cases: Application-specific business operations orchestrated by the domain

```mermaid
graph TB
subgraph "Domain Layer"
E1["Entities<br/>post.dart, product.dart, user.dart"]
R1["Repositories<br/>auth_repository.dart, post_repository.dart, product_repository.dart"]
U1["Use Cases<br/>get_posts_usecase.dart, get_products_usecase.dart, login_usecase.dart"]
end
subgraph "Core Layer"
F1["Failures<br/>failures.dart"]
end
subgraph "Data Layer"
D1["Repositories Impl<br/>auth_repository_impl.dart, post_repository_impl.dart, product_repository_impl.dart"]
end
E1 --> R1
R1 --> U1
U1 --> F1
R1 -.implements.-> D1
```

**Diagram sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Core Components
- Entities represent immutable business concepts with value semantics and minimal behavior. They expose computed properties and copyWith methods to maintain immutability and enable safe transformations.
- Use Cases are small, focused operations that orchestrate interactions with repositories to fulfill application-specific goals. They return Either<Failure, T> to unify success and failure handling.
- Repository Interfaces define contracts for data access without binding to any specific storage or network technology. Implementations live in the Data Layer.

Key patterns:
- Immutability via const constructors and copyWith
- Business rules embedded as getters (e.g., discounted price)
- Failure modeling via a sealed Failure hierarchy
- Either<Failure, T> for robust error propagation

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Architecture Overview
The Domain Layer adheres to dependency inversion:
- Use Cases depend on repository interfaces, not implementations
- Data Layer implementations depend on Domain interfaces
- Failures are modeled in the Core Layer and consumed by both Domain and Data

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
class AuthRepository {
<<abstract>>
+login(username,password) Future<Either<Failure,User>>
+getCachedUser() Future<Either<Failure,User>>
+cacheUser(user) Future<Either<Failure,void>>
+logout() Future<Either<Failure,void>>
+isLoggedIn() Future<Either<Failure,bool>>
}
class PostRepository {
<<abstract>>
+getPosts(limit,skip) Future<Either<Failure,List<Post>>>
+getPostById(id) Future<Either<Failure,Post>>
}
class ProductRepository {
<<abstract>>
+getProducts(limit,skip) Future<Either<Failure,List<Product>>>
+getProductById(id) Future<Either<Failure,Product>>
}
class GetPostsUseCase {
-PostRepository _repository
+call(limit,skip) Future<Either<Failure,List<Post>>>
}
class GetProductsUseCase {
-ProductRepository _repository
+call(limit,skip) Future<Either<Failure,List<Product>>>
}
class LoginUseCase {
-AuthRepository _repository
+call(username,password) Future<Either<Failure,User>>
}
Post <|.. PostRepository
Product <|.. ProductRepository
User <|.. AuthRepository
GetPostsUseCase --> PostRepository
GetProductsUseCase --> ProductRepository
LoginUseCase --> AuthRepository
```

**Diagram sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

## Detailed Component Analysis

### Entities
- Post: Represents a blog post with metadata, tags, and reaction count. Provides copyWith for immutable updates.
- Product: Represents a product with pricing, discount, inventory, and media assets. Exposes discountedPrice computed property.
- User: Represents an authenticated user with profile and optional tokens. Exposes fullName computed property.

Design notes:
- Entities are thin data holders with value semantics
- copyWith enables functional-style transformations
- Computed properties encapsulate business rules close to data

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)

### Use Cases
- GetPostsUseCase: Fetches paginated posts via PostRepository
- GetPostByIdUseCase: Fetches a single post by ID via PostRepository
- GetProductsUseCase: Fetches paginated products via ProductRepository
- GetProductByIdUseCase: Fetches a single product by ID via ProductRepository
- LoginUseCase: Authenticates a user via AuthRepository

Implementation pattern:
- Each use case holds a private repository dependency
- The call method delegates to the repository and returns Either<Failure, T>
- This pattern isolates business operations from data access concerns

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant UC as "GetPostsUseCase"
participant Repo as "PostRepository"
Caller->>UC : "call(limit, skip)"
UC->>Repo : "getPosts(limit, skip)"
Repo-->>UC : "Either<Failure, List<Post>>"
UC-->>Caller : "Either<Failure, List<Post>>"
```

**Diagram sources**
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)

**Section sources**
- [get_posts_usecase.dart](file://lib/domain/usecases/get_posts_usecase.dart#L1-L28)
- [get_products_usecase.dart](file://lib/domain/usecases/get_products_usecase.dart#L1-L28)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

### Repository Interfaces
- AuthRepository: Defines authentication and caching operations returning Either<Failure, T>
- PostRepository: Defines post retrieval operations
- ProductRepository: Defines product retrieval operations

Contract characteristics:
- Methods accept domain entities and return domain entities
- All methods return Either<Failure, T> to unify error handling
- No mention of specific storage or networking technologies

**Section sources**
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)

### Dependency Inversion in Practice
The Data Layer implements Domain interfaces, ensuring the Domain remains independent of external frameworks and data sources.

```mermaid
classDiagram
class AuthRepositoryImpl {
-AuthRemoteDataSource _remoteDataSource
-AuthLocalDataSource _localDataSource
+login(...) Future<Either<Failure,User>>
+getCachedUser() Future<Either<Failure,User>>
+cacheUser(user) Future<Either<Failure,void>>
+logout() Future<Either<Failure,void>>
+isLoggedIn() Future<Either<Failure,bool>>
}
class PostRepositoryImpl {
-PostRemoteDataSource _remoteDataSource
+getPosts(...) Future<Either<Failure,List<Post>>>
+getPostById(id) Future<Either<Failure,Post>>
}
class ProductRepositoryImpl {
-ProductRemoteDataSource _remoteDataSource
+getProducts(...) Future<Either<Failure,List<Product>>>
+getProductById(id) Future<Either<Failure,Product>>
}
AuthRepository <|.. AuthRepositoryImpl
PostRepository <|.. PostRepositoryImpl
ProductRepository <|.. ProductRepositoryImpl
```

**Diagram sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)

**Section sources**
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)

## Dependency Analysis
- Domain depends on Core for Failure modeling
- Data implementations depend on Domain interfaces
- Use Cases depend on Domain repositories
- Entities are consumed by repositories and returned to callers

```mermaid
graph LR
Core["Core/Failures"] --> Domain["Domain"]
Domain --> UseCases["Use Cases"]
Domain --> Repos["Repositories (Interfaces)"]
Repos --> DataImpl["Data/Repositories (Implementations)"]
Entities["Entities"] --> Repos
Entities --> UseCases
```

**Diagram sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)

**Section sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [post_repository.dart](file://lib/domain/repositories/post_repository.dart#L1-L13)
- [product_repository.dart](file://lib/domain/repositories/product_repository.dart#L1-L13)
- [auth_repository_impl.dart](file://lib/data/repositories/auth_repository_impl.dart#L1-L84)
- [post_repository_impl.dart](file://lib/data/repositories/post_repository_impl.dart#L1-L44)
- [product_repository_impl.dart](file://lib/data/repositories/product_repository_impl.dart#L1-L44)

## Performance Considerations
- Prefer immutable entities and copyWith to avoid defensive copying overhead
- Keep use cases thin; delegate heavy work to repositories to maintain testability
- Use Either<Failure, T> to short-circuit error handling early and reduce branching
- Avoid unnecessary conversions between domain and data models; keep conversions localized in adapters or repositories

## Troubleshooting Guide
Common issues and resolutions:
- Unexpected nulls or missing fields: Verify entity const constructors and ensure all required fields are supplied
- Confusion around error handling: Use the Failure subclasses to categorize errors consistently
- Repository misuse: Ensure repositories are called only through interfaces; implementations belong in the Data Layer
- Copy semantics: Use copyWith to produce new instances rather than mutating existing ones

**Section sources**
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Conclusion
The Domain Layer cleanly separates business concepts, operations, and data access contracts. By modeling entities as immutable data holders, encapsulating business rules in computed properties, and enforcing dependency inversion via repository interfaces, the system remains flexible, testable, and independent of external frameworks and data sources. Extending the domain involves adding new entities, repository interfaces, and use cases while keeping implementations in the Data Layer.