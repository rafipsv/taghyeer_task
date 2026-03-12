<div align="center">
  
  # 🛍️ **Taghyeer Task**
  
  ### *A Modern Flutter E-Commerce App with Clean Architecture*
  
  <img src="https://img.shields.io/badge/Flutter-3.19.6-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.3.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/GetX-State%20Management-9C27B0?style=for-the-badge&logoColor=white" alt="GetX">
  <img src="https://img.shields.io/badge/Clean-Architecture-4CAF50?style=for-the-badge&logoColor=white" alt="Clean Architecture">
  
  <br><br>
  <img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&size=18&duration=3000&pause=1000&color=9C27B0&center=true&vCenter=true&multiline=true&repeat=true&width=600&height=100&lines=🔐+User+Authentication+%7C+📦+Products+Catalog+%7C+📝+Posts+Feed;🌙+Dark+Theme+%7C+💾+Local+Caching+%7C+🔄+Pagination" alt="Typing SVG">
  
</div>

---

## 📑 **Table of Contents**

- [✨ Features](#-features)
- [🏗️ Architecture Overview](#️-architecture-overview)
- [📂 Project Structure](#-project-structure)
- [🔄 Application Flow](#-application-flow)
- [🎯 Presentation Layer Deep Dive](#-presentation-layer-deep-dive)
- [🔐 Authentication Flow](#-authentication-flow)
- [📦 Products Module Flow](#-products-module-flow)
- [📝 Posts Module Flow](#-posts-module-flow)
- [⚙️ Settings Module Flow](#️-settings-module-flow)
- [🛠️ Technical Stack](#️-technical-stack)
- [🚀 Getting Started](#-getting-started)
- [📱 Screenshots](#-screenshots)

---

## ✨ **Features**

| Feature | Description |
|---------|-------------|
| 🔐 **User Authentication** | Secure login with JWT tokens, auto-login on app restart |
| 📦 **Products Catalog** | Browse products with pagination, pull-to-refresh, infinite scroll |
| 📝 **Posts Feed** | Read posts with reactions, tags, and detailed view |
| 🌙 **Theme Switching** | Toggle between light and dark themes with persistence |
| 💾 **Local Caching** | GetStorage for user session and theme preferences |
| 🔄 **Smart Pagination** | Load more on scroll with loading indicators |
| 📱 **Responsive Design** | Adaptive UI with shimmer loading states |
| ⚡ **Error Handling** | Comprehensive error states with retry functionality |

---

## 🏗️ **Architecture Overview**

This project follows **Clean Architecture** principles with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐  │
│  │   Screens   │  │  Widgets    │  │     Controllers         │  │
│  │             │──│             │──│  (GetX Controllers)     │  │
│  └─────────────┘  └─────────────┘  └─────────────────────────┘  │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                          DOMAIN LAYER                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐  │
│  │  Entities   │  │ Repositories│  │      Use Cases          │  │
│  │ (Business)  │──│  (Abstract) │──│   (Business Logic)      │  │
│  └─────────────┘  └─────────────┘  └─────────────────────────┘  │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                           DATA LAYER                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐  │
│  │ DataSources │  │   Models    │  │   Repository Impl       │  │
│  │(Remote/Local)│─│  (DTOs)     │──│   (Concrete)            │  │
│  └─────────────┘  └─────────────┘  └─────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📂 **Project Structure**

```
lib/
├── 📁 app/                          # Application Layer
│   ├── 📁 bindings/                 # GetX Dependency Bindings
│   │   ├── auth_binding.dart        # Auth module DI
│   │   ├── initial_binding.dart     # App-wide DI
│   │   ├── product_binding.dart     # Products DI
│   │   └── post_binding.dart        # Posts DI
│   │
│   ├── 📁 controllers/              # GetX State Controllers
│   │   ├── auth_controller.dart     # 🔐 Auth state management
│   │   ├── product_controller.dart  # 📦 Products state
│   │   ├── post_controller.dart     # 📝 Posts state
│   │   └── settings_controller.dart # ⚙️ Settings state
│   │
│   ├── 📁 routes/                   # Navigation
│   │   ├── app_pages.dart           # Route definitions
│   │   └── app_routes.dart          # Route constants
│   │
│   └── 📁 theme/                    # Theming
│       ├── app_theme.dart           # Theme definitions
│       └── theme_controller.dart    # Theme state
│
├── 📁 core/                         # Core Utilities
│   ├── 📁 constants/                # App constants
│   ├── 📁 errors/                   # Failure classes
│   ├── 📁 network/                  # Network layer
│   └── 📁 utils/                    # Helper utilities
│
├── 📁 data/                         # Data Layer
│   ├── 📁 datasources/              # Data sources
│   │   ├── auth_local_datasource.dart
│   │   ├── auth_remote_datasource.dart
│   │   ├── product_remote_datasource.dart
│   │   └── post_remote_datasource.dart
│   │
│   ├── 📁 models/                   # Data models (DTOs)
│   │   ├── user_model.dart
│   │   ├── product_model.dart
│   │   └── post_model.dart
│   │
│   └── 📁 repositories/             # Repository implementations
│       ├── auth_repository_impl.dart
│       ├── product_repository_impl.dart
│       └── post_repository_impl.dart
│
├── 📁 domain/                       # Domain Layer
│   ├── 📁 entities/                 # Business entities
│   │   ├── user.dart
│   │   ├── product.dart
│   │   └── post.dart
│   │
│   ├── 📁 repositories/             # Repository interfaces
│   │   ├── auth_repository.dart
│   │   ├── product_repository.dart
│   │   └── post_repository.dart
│   │
│   └── 📁 usecases/                 # Business logic
│       ├── login_usecase.dart
│       ├── get_products_usecase.dart
│       └── get_posts_usecase.dart
│
├── 📁 presentation/                 # Presentation Layer
│   ├── 📁 screens/                  # Screen widgets
│   │   ├── 📁 auth/
│   │   │   └── login_screen.dart
│   │   ├── 📁 main/
│   │   │   └── main_screen.dart
│   │   ├── 📁 products/
│   │   │   ├── products_screen.dart
│   │   │   └── product_detail_screen.dart
│   │   ├── 📁 posts/
│   │   │   ├── posts_screen.dart
│   │   │   └── post_detail_screen.dart
│   │   └── 📁 settings/
│   │       └── settings_screen.dart
│   │
│   └── 📁 widgets/                  # Reusable widgets
│       ├── 📁 common/
│       │   ├── loading_shimmer.dart
│       │   ├── error_widget.dart
│       │   ├── empty_widget.dart
│       │   └── loading_indicator.dart
│       ├── 📁 products/
│       │   └── product_card.dart
│       ├── 📁 posts/
│       │   └── post_card.dart
│       └── 📁 settings/
│           ├── user_profile_card.dart
│           ├── theme_toggle_tile.dart
│           └── logout_tile.dart
│
└── main.dart                        # App entry point
```

---

## 🔄 **Application Flow**

### Complete User Journey Flow

```mermaid
graph TB
    START([🚀 App Launch]) --> INIT{Check Auth Status}
    
    INIT -->|Token Exists| AUTO[Auto Login]
    INIT -->|No Token| LOGIN[Login Screen]
    
    AUTO --> MAIN[Main Screen]
    LOGIN --> AUTH[Authenticate]
    
    AUTH -->|Success| SAVE[Save Token to GetStorage]
    AUTH -->|Failure| ERROR[Show Error]
    ERROR --> LOGIN
    
    SAVE --> MAIN
    
    MAIN --> TABS{Bottom Navigation}
    
    TABS -->|Products| PROD[Products Tab]
    TABS -->|Posts| POST[Posts Tab]
    TABS -->|Settings| SET[Settings Tab]
    
    PROD --> PROD_LIST[Load Products]
    PROD_LIST --> PROD_SHOW[Display Product List]
    PROD_SHOW --> PROD_TAP{User Taps Product}
    PROD_TAP --> PROD_DETAIL[Product Detail Screen]
    
    POST --> POST_LIST[Load Posts]
    POST_LIST --> POST_SHOW[Display Post List]
    POST_SHOW --> POST_TAP{User Taps Post}
    POST_TAP --> POST_DETAIL[Post Detail Screen]
    
    SET --> SET_SHOW[Show Settings]
    SET_SHOW --> THEME{Toggle Theme}
    SET_SHOW --> LOGOUT{Tap Logout}
    
    THEME --> THEME_CHANGE[Update Theme]
    THEME_CHANGE --> SET_SHOW
    
    LOGOUT --> CONFIRM[Show Confirmation]
    CONFIRM -->|Yes| CLEAR[Clear Session]
    CLEAR --> LOGIN
    CONFIRM -->|No| SET_SHOW
```

---

## 🎯 **Presentation Layer Deep Dive**

### Widget Architecture & Reusability

The presentation layer is organized with **reusable widgets** for maximum code efficiency:

```mermaid
graph LR
    subgraph "📱 SCREENS"
        LS[LoginScreen]
        PS[ProductsScreen]
        PSS[PostsScreen]
        SS[SettingsScreen]
    end
    
    subgraph "🧩 COMMON WIDGETS"
        LSIM[LoadingShimmer]
        EW[ErrorWidget]
        EMP[EmptyWidget]
        LI[LoadingIndicator]
    end
    
    subgraph "📦 DOMAIN WIDGETS"
        PC[ProductCard]
        POC[PostCard]
        UPC[UserProfileCard]
        TTT[ThemeToggleTile]
        LT[LogoutTile]
    end
    
    LS --> LSIM
    LS --> EW
    
    PS --> LSIM
    PS --> EW
    PS --> EMP
    PS --> LI
    PS --> PC
    
    PSS --> LSIM
    PSS --> EW
    PSS --> EMP
    PSS --> LI
    PSS --> POC
    
    SS --> UPC
    SS --> TTT
    SS --> LT
```

### Widget Trigger Flow

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant S as 📱 Screen
    participant C as 🎮 Controller
    participant UC as 📋 UseCase
    participant R as 🗄️ Repository
    participant DS as 🌐 DataSource
    participant API as ☁️ DummyJSON API

    U->>S: Pull to Refresh
    S->>C: refreshProducts()
    C->>C: Set loading = true
    C->>UC: call()
    UC->>R: getProducts()
    R->>DS: fetchProducts()
    DS->>API: GET /products
    
    API-->>DS: JSON Response
    DS-->>R: ProductModel List
    R-->>UC: Product List
    UC-->>C: Either<Failure, List<Product>>
    
    C->>C: Update products list
    C->>C: Set loading = false
    C-->>S: UI Rebuilds (Obx)
    S-->>U: Show Updated List
```

---

## 🔐 **Authentication Flow**

### Login Process Architecture

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant LS as 📱 LoginScreen
    participant AC as 🎮 AuthController
    participant LUC as 📋 LoginUseCase
    participant AR as 🗄️ AuthRepository
    participant RDS as 🌐 RemoteDataSource
    participant LDS as 💾 LocalDataSource
    participant API as ☁️ DummyJSON API
    participant GS as 📦 GetStorage

    U->>LS: Enter credentials
    U->>LS: Tap Sign In
    LS->>AC: login()
    AC->>AC: Validate form
    AC->>LUC: call(username, password)
    LUC->>AR: login()
    AR->>RDS: login(username, password)
    RDS->>API: POST /auth/login
    
    alt Success
        API-->>RDS: User + Token
        RDS-->>AR: UserModel
        AR->>LDS: saveUser(user)
        LDS->>GS: write(user, token)
        GS-->>LDS: Success
        LDS-->>AR: Success
        AR-->>LUC: User Entity
        LUC-->>AC: Right(User)
        AC->>AC: Set user, isLoggedIn
        AC->>LS: Navigate to Main
        LS-->>U: Show Main Screen
    else Failure
        API-->>RDS: Error
        RDS-->>AR: Exception
        AR-->>LUC: Left(Failure)
        LUC-->>AC: Left(Failure)
        AC->>AC: Set errorMessage
        AC-->>LS: UI Updates
        LS-->>U: Show Error Message
    end
```

### Auto-Login Flow

```mermaid
graph TB
    START([App Start]) --> CHECK{Check GetStorage}
    CHECK -->|Has Token| VALIDATE[Validate Token]
    CHECK -->|No Token| LOGIN[Show Login Screen]
    
    VALIDATE --> API{Call /auth/me}
    API -->|Valid| USER[Get User Data]
    API -->|Invalid| CLEAR[Clear Storage]
    
    USER --> SET[Set AuthController.user]
    SET --> MAIN[Navigate to Main]
    
    CLEAR --> LOGIN
```

---

## 📦 **Products Module Flow**

### Product Loading & Pagination

```mermaid
stateDiagram-v2
    [*] --> Initial
    Initial --> Loading: loadProducts()
    
    Loading --> Error: API Failure
    Loading --> Loaded: API Success
    
    Error --> Loading: retry()
    Error --> Empty: No Products
    
    Loaded --> LoadingMore: Scroll to Bottom
    LoadingMore --> Loaded: More Products
    LoadingMore --> AllLoaded: No More Products
    
    Loaded --> Refreshing: Pull to Refresh
    Refreshing --> Loaded: Refresh Complete
    
    Empty --> Loading: loadProducts()
    AllLoaded --> [*]
```

### Product Detail Navigation

```mermaid
graph LR
    A[ProductsScreen] -->|User Taps Card| B[ProductCard.onTap]
    B --> C[Get.to ProductDetailScreen]
    C --> D[ProductDetailScreen]
    D -->|Hero Animation| E[Product Image]
    D --> F[Product Info]
    D --> G[Price & Rating]
    D --> H[Reviews Section]
    D -->|Back Button| A
```

---

## 📝 **Posts Module Flow**

### Posts Loading Architecture

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant PS as 📱 PostsScreen
    participant PC as 🎮 PostController
    participant GPU as 📋 GetPostsUseCase
    participant PR as 🗄️ PostRepository
    participant PDS as 🌐 PostDataSource
    participant API as ☁️ DummyJSON API

    U->>PS: Open Posts Tab
    PS->>PC: onInit()
    PC->>PC: loadPosts()
    PC->>PC: isLoading = true
    PC->>GPU: call(limit: 10, skip: 0)
    GPU->>PR: getPosts(10, 0)
    PR->>PDS: fetchPosts(10, 0)
    PDS->>API: GET /posts?limit=10&skip=0
    
    API-->>PDS: Posts JSON
    Note over PDS: Parse reactions<br/>(Map or int)
    PDS-->>PR: List<PostModel>
    PR-->>GPU: List<Post>
    GPU-->>PC: Right(List<Post>)
    
    PC->>PC: posts.addAll()
    PC->>PC: isLoading = false
    PC-->>PS: Obx triggers rebuild
    PS-->>U: Display Posts List
```

### Reactions Parsing Logic

The DummyJSON API returns `reactions` in two formats:
- **Format 1**: `reactions: 192` (integer)
- **Format 2**: `reactions: { likes: 192, dislikes: 25 }` (object)

```dart
// Smart parsing handles both formats
int reactionsCount = 0;
final reactionsData = json['reactions'];
if (reactionsData is int) {
  reactionsCount = reactionsData;
} else if (reactionsData is Map<String, dynamic>) {
  reactionsCount = (reactionsData['likes'] ?? 0) + 
                   (reactionsData['dislikes'] ?? 0);
}
```

---

## ⚙️ **Settings Module Flow**

### Theme Switching Flow

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant SS as 📱 SettingsScreen
    participant SC as 🎮 SettingsController
    participant TC as 🎨 ThemeController
    participant GS as 📦 GetStorage

    U->>SS: Toggle Theme Switch
    SS->>SC: toggleTheme()
    SC->>TC: toggleTheme()
    TC->>TC: isDarkMode = !isDarkMode
    TC->>GS: write('isDarkMode', value)
    TC->>TC: Get.changeTheme()
    TC-->>SS: UI Updates
    SS-->>U: Theme Changed
```

### Logout Flow with Controller Cleanup

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant SS as 📱 SettingsScreen
    participant LT as 🧩 LogoutTile
    participant SC as 🎮 SettingsController
    participant AR as 🗄️ AuthRepository
    participant LDS as 💾 LocalDataSource
    participant AC as 🎮 AuthController
    participant GS as 📦 GetStorage

    U->>SS: Tap Logout
    SS->>LT: Show Confirmation Dialog
    U->>LT: Confirm Logout
    LT->>SC: onLogout()
    SC->>AR: logout()
    AR->>LDS: clearUser()
    LDS->>GS: remove('user', 'token')
    GS-->>LDS: Success
    LDS-->>AR: Success
    AR-->>SC: Right(void)
    
    SC->>AC: clearUser()
    AC->>AC: user = null, isLoggedIn = false
    
    SC->>SC: Get.offAll(LoginScreen, binding: AuthBinding())
    Note over SC: Fresh AuthController<br/>with new TextEditingControllers
    SC-->>U: Navigate to Login Screen
```

---

## 🛠️ **Technical Stack**

### Core Technologies

| Category | Technology | Purpose |
|----------|-----------|---------|
| **Framework** | Flutter 3.19.6 | Cross-platform UI |
| **Language** | Dart 3.3.0 | Programming language |
| **State Management** | GetX | Reactive state, routing, DI |
| **Architecture** | Clean Architecture | Separation of concerns |
| **Local Storage** | GetStorage | Key-value caching |
| **HTTP Client** | Dio | Network requests |
| **Functional Programming** | dartz | Either type for error handling |
| **Network Info** | connectivity_plus | Connectivity checking |
| **Image Caching** | cached_network_image | Efficient image loading |
| **Loading Animation** | shimmer | Skeleton loading |

### API Integration

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/auth/login` | POST | User authentication |
| `/auth/me` | GET | Get current user |
| `/products` | GET | Fetch products with pagination |
| `/products/{id}` | GET | Get product details |
| `/posts` | GET | Fetch posts with pagination |
| `/posts/{id}` | GET | Get post details |

---

## 🚀 **Getting Started**

### Prerequisites

- Flutter SDK 3.19.6 or higher
- Dart SDK 3.3.0 or higher
- Android Studio / VS Code
- Android Emulator / iOS Simulator

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd taghyeer_task

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Demo Credentials

```
Username: emilys
Password: emilyspass
```

### Build Commands

```bash
# Run in debug mode
flutter run

# Build APK
flutter build apk

# Build for iOS
flutter build ios

# Run tests
flutter test

# Analyze code
flutter analyze
```

---

## 📱 **Screenshots**

### Authentication Flow

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│                 │     │                 │     │                 │
│   🛍️ App Logo   │     │   Loading...    │     │   ✅ Success    │
│                 │     │                 │     │                 │
│  ┌───────────┐  │     │   ████████░░    │     │   Navigating    │
│  │ Username  │  │     │   ████████░░    │     │   to Main...    │
│  └───────────┘  │     │   ████████░░    │     │                 │
│                 │     │                 │     │                 │
│  ┌───────────┐  │     └─────────────────┘     └─────────────────┘
│  │ Password  │  │
│  └───────────┘  │
│                 │
│  [  Sign In  ]  │
│                 │
│  Demo: emilys   │
│  Pass: emilys...│
│                 │
└─────────────────┘
```

### Main App Flow

```
┌─────────────────────────────────────────────────────────────┐
│                      🏠 Main Screen                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  📦 Products Tab    │    📝 Posts Tab    │    ⚙️ Settings │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                              │
│  ┌─────────────────────────────────────────────────────────┐│
│  │                                                         ││
│  │   ┌─────┐  Product Title                               ││
│  │   │ IMG │  $99.99  ★ 4.5                               ││
│  │   └─────┘  Description preview...                       ││
│  │                                                         ││
│  │   ┌─────┐  Another Product                              ││
│  │   │ IMG │  $149.99  ★ 4.8                               ││
│  │   └─────┘  Great product description...                 ││
│  │                                                         ││
│  │   ┌─────┐  Third Product                                ││
│  │   │ IMG │  $79.99  ★ 4.2                                ││
│  │   └─────┘  Amazing product details...                   ││
│  │                                                         ││
│  │              ○ Loading more...                          ││
│  │                                                         ││
│  └─────────────────────────────────────────────────────────┘│
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │   Products   │  │    Posts     │  │   Settings   │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

---

## 📊 **Code Metrics**

| Metric | Value |
|--------|-------|
| Total Lines of Code | ~3,500+ |
| Number of Screens | 6 |
| Number of Widgets | 11 |
| Number of Controllers | 4 |
| Number of Use Cases | 3 |
| Code Reduction via Refactoring | 78% |

---

## 🤝 **Contributing**

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<div align="center">
  
  ### 🌟 Made with ❤️ using Flutter & Clean Architecture 🌟
  
  <img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&size=14&duration=2000&pause=500&color=9C27B0&center=true&vCenter=true&repeat=true&width=400&lines=Happy+Coding!+🚀;Built+with+Clean+Architecture+✨;Powered+by+GetX+💜" alt="Typing SVG">
  
</div>
