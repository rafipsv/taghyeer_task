# Business Entities

<cite>
**Referenced Files in This Document**
- [user.dart](file://lib/domain/entities/user.dart)
- [post.dart](file://lib/domain/entities/post.dart)
- [product.dart](file://lib/domain/entities/product.dart)
- [user_model.dart](file://lib/data/models/user_model.dart)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart)
- [failures.dart](file://lib/core/errors/failures.dart)
- [exceptions.dart](file://lib/core/errors/exceptions.dart)
- [app_utils.dart](file://lib/core/utils/app_utils.dart)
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
This document focuses on the business entities in the Domain Layer, with special emphasis on the User entity. It explains entity properties, immutability patterns, value object usage, validation logic, construction, equality semantics, serialization, lifecycle, business constraints, and integration with use cases and repositories. The User entity is modeled as a simple immutable data class with a derived computed property and a functional copy mechanism. Supporting data models and repositories demonstrate how domain entities integrate with infrastructure concerns such as JSON serialization and persistence boundaries.

## Project Structure
The Domain Layer contains:
- Entities: immutable value-like objects representing core business concepts
- Repositories: abstract boundaries for data access
- Use Cases: application-specific workflows orchestrating domain entities and repositories

The following diagram shows the relationship between the User entity, its data model, and the authentication use case and repository.

```mermaid
graph TB
subgraph "Domain Layer"
U["User (entity)"]
PU["Post (entity)"]
PR["Product (entity)"]
AR["AuthRepository (interface)"]
LU["LoginUseCase"]
end
subgraph "Data Layer"
UM["UserModel (data model)"]
end
subgraph "Core"
F["Failures (errors)"]
E["Exceptions"]
AU["AppUtils"]
end
LU --> AR
AR --> U
UM --> U
AU --> E
AU --> F
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)

## Core Components
- User entity: Immutable record-like object with identity and attributes, plus a computed full name property and a functional copy method.
- Post entity: Immutable record-like object representing a post with tags and reactions.
- Product entity: Immutable record-like object with pricing and discount calculations via a computed property and a functional copy method.
- UserModel: Data model extending the User entity, adding JSON serialization and conversion helpers.
- AuthRepository: Domain boundary for authentication operations returning Either<Failure, User>.
- LoginUseCase: Application use case delegating to the AuthRepository and returning Either<Failure, User>.

Key characteristics:
- Immutability: All entities are constructed with final fields and expose no setters.
- Functional updates: Entities provide copyWith methods returning new instances with selected fields updated.
- Derived properties: Entities compute values (e.g., User.fullName, Product.discountedPrice).
- Serialization: Entities themselves do not define serialization; data models (e.g., UserModel) provide JSON conversion.

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

## Architecture Overview
The Domain Layer enforces a clean separation:
- Entities encapsulate business facts and derived behavior.
- Repositories abstract data access and return Either<Failure, T> to centralize error handling.
- Use cases orchestrate workflows using entities and repositories.
- Data models bridge domain entities to external formats (JSON) and persistence.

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
class AuthRepository {
<<interface>>
+login(username,password)
+getCachedUser()
+cacheUser(user)
+logout()
+isLoggedIn()
}
class LoginUseCase {
-AuthRepository _repository
+call(username,password)
}
UserModel --|> User : "extends"
LoginUseCase --> AuthRepository : "depends on"
AuthRepository --> User : "returns"
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

## Detailed Component Analysis

### User Entity
- Purpose: Represents an authenticated user with identity and profile attributes.
- Properties:
  - Identity: id
  - Credentials/profile: username, email, firstName, lastName, gender, image
  - Tokens: token, refreshToken (optional)
- Computed property: fullName derived from firstName and lastName.
- Construction: Built with a named constructor requiring all non-optional fields; all fields are final.
- Equality: Inherited from Dart’s default equality semantics for records-like classes (same field values considered equal).
- Immutability pattern: No setters; mutation occurs via copyWith returning a new instance.
- Copy mechanism: copyWith accepts optional overrides; unspecified fields retain current values.
- Serialization: Not defined in the entity; handled by data models.

Usage examples (paths only):
- Constructing a user: [user.dart](file://lib/domain/entities/user.dart#L12-L22)
- Accessing fullName: [user.dart](file://lib/domain/entities/user.dart#L24)
- Creating a modified copy: [user.dart](file://lib/domain/entities/user.dart#L26-L48)

Integration with use cases and repositories:
- Authentication returns Either<Failure, User> from AuthRepository.
- LoginUseCase delegates to AuthRepository and returns Either<Failure, User>.

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)

### Post Entity
- Purpose: Represents a post with metadata, tags, and engagement metrics.
- Properties: id, title, body, tags (List<String>), userId, reactions (int).
- Behavior: Provides copyWith for functional updates.
- Equality: Inherits default equality semantics for record-like classes.

Usage examples (paths only):
- Constructing a post: [post.dart](file://lib/domain/entities/post.dart#L9-L16)
- Functional update: [post.dart](file://lib/domain/entities/post.dart#L18-L34)

**Section sources**
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)

### Product Entity
- Purpose: Represents a product with pricing, inventory, and rating details.
- Properties: id, title, description, category, price, discountPercentage, rating, stock, tags, thumbnail, images.
- Computed property: discountedPrice derived from price and discountPercentage.
- Behavior: Provides copyWith for functional updates.

Usage examples (paths only):
- Constructing a product: [product.dart](file://lib/domain/entities/product.dart#L14-L26)
- Accessing discountedPrice: [product.dart](file://lib/domain/entities/product.dart#L28)
- Functional update: [product.dart](file://lib/domain/entities/product.dart#L30-L56)

**Section sources**
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)

### Data Model: UserModel
- Purpose: Bridges the domain User entity to external formats (JSON) and persistence.
- Extends User: Inherits all entity properties and behaviors.
- Capabilities:
  - fromJson: Creates a UserModel from a JSON map.
  - toJson: Serializes a UserModel to a JSON map.
  - fromEntity: Converts a domain User to a UserModel.

Usage examples (paths only):
- JSON deserialization: [user_model.dart](file://lib/data/models/user_model.dart#L16-L28)
- JSON serialization: [user_model.dart](file://lib/data/models/user_model.dart#L30-L42)
- Domain-to-model conversion: [user_model.dart](file://lib/data/models/user_model.dart#L44-L56)

**Section sources**
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)

### Validation and Error Handling
- Validation utilities: AppUtils provides isValidEmail, isValidPassword, and isValidUsername.
- Domain validation: Entities do not enforce validation; validation is typically performed at the application boundary or by services before constructing entities.
- Error modeling: Failures represent domain/application errors; exceptions capture transport/infrastructure issues; AppUtils converts exceptions to failures.

Usage examples (paths only):
- Email validation: [app_utils.dart](file://lib/core/utils/app_utils.dart#L108-L113)
- Password validation: [app_utils.dart](file://lib/core/utils/app_utils.dart#L116-L118)
- Username validation: [app_utils.dart](file://lib/core/utils/app_utils.dart#L121-L123)
- Exception-to-failure mapping: [app_utils.dart](file://lib/core/utils/app_utils.dart#L78-L99)
- Failure hierarchy: [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- Exception hierarchy: [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

**Section sources**
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

### Authentication Workflow (Sequence)
This sequence illustrates how the LoginUseCase interacts with the AuthRepository to obtain a User and propagate potential failures.

```mermaid
sequenceDiagram
participant UC as "LoginUseCase"
participant Repo as "AuthRepository"
participant Domain as "User (entity)"
participant Err as "Failure"
UC->>Repo : "login(username, password)"
alt "Success"
Repo-->>UC : "Either<Err, User>"
UC-->>Domain : "return User"
else "Failure"
Repo-->>UC : "Either<Err, User>"
UC-->>Err : "propagate Failure"
end
```

**Diagram sources**
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)

## Dependency Analysis
- Entities depend only on primitive types and collections; they are free of external dependencies.
- Data models depend on entities to maintain a unidirectional dependency from data to domain.
- Use cases depend on repositories; repositories define the contract for data access.
- Error handling is centralized in the core module and consumed by use cases and repositories.

```mermaid
graph LR
U["User (entity)"] --> UM["UserModel (data model)"]
PU["Post (entity)"] --> PR["Product (entity)"]
LU["LoginUseCase"] --> AR["AuthRepository (interface)"]
AR --> U
AU["AppUtils"] --> E["Exceptions"]
AU --> F["Failures"]
```

**Diagram sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [user_model.dart](file://lib/data/models/user_model.dart#L1-L58)
- [post.dart](file://lib/domain/entities/post.dart#L1-L36)
- [product.dart](file://lib/domain/entities/product.dart#L1-L58)
- [login_usecase.dart](file://lib/domain/usecases/login_usecase.dart#L1-L18)
- [auth_repository.dart](file://lib/domain/repositories/auth_repository.dart#L1-L19)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L1-L125)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

## Performance Considerations
- Immutability and copyWith: Functional updates avoid shared mutable state but create new objects; use copyWith judiciously to minimize allocations in hot loops.
- Derived properties: Computed values like fullName and discountedPrice are O(1) reads; caching is unnecessary for simple computations.
- Collections: Lists in entities are final; prefer immutable lists or defensive copying at boundaries if mutation is possible upstream.
- Serialization: Offload JSON conversion to data models to keep entities lightweight and reusable across contexts.

## Troubleshooting Guide
Common issues and resolutions:
- Incorrect equality assumptions: Entities rely on default equality semantics; ensure you compare by value when expecting equality.
- Missing validation: Entities do not validate; apply validation at the application boundary using AppUtils helpers before constructing entities.
- Error propagation: Use either the Failure hierarchy or exceptions; convert exceptions to failures using AppUtils.exceptionToFailure.
- Token handling: User tokens are optional; ensure downstream logic handles nullability appropriately.

**Section sources**
- [user.dart](file://lib/domain/entities/user.dart#L1-L50)
- [app_utils.dart](file://lib/core/utils/app_utils.dart#L78-L99)
- [failures.dart](file://lib/core/errors/failures.dart#L1-L85)
- [exceptions.dart](file://lib/core/errors/exceptions.dart#L1-L80)

## Conclusion
The Domain Layer’s entities are intentionally simple and immutable, focusing on representing core business concepts with minimal coupling. The User entity demonstrates immutability, functional updates, and computed properties, while data models handle serialization. Repositories and use cases integrate entities into application workflows, returning Either<Failure, T> to centralize error handling. Validation is applied at the application boundary using utility helpers, keeping entities focused on business facts and derived behavior.