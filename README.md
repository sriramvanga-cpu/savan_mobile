<<<<<<< HEAD
# savaan_mobile
=======
# Savaan Mobile

A premium, production-ready Flutter application built with Clean Architecture, Feature-First organization, and state-of-the-art Flutter libraries. Designed to scale seamlessly to millions of users.

---

## 🏗️ Architecture Design

This project uses a hybrid of **Clean Architecture** and **Feature-First Architecture** combined with **SOLID Principles** to ensure absolute decoupling, testability, and modularity.

```mermaid
graph TD
    App[Main Entrypoint] --> Core[Core Module]
    App --> Shared[Shared Module]
    App --> Features[Features Module]

    subgraph Features Module
        FeatureA[feature: dashboard]
        FeatureB[feature: settings...]
        
        FeatureA --> Presentation[Presentation Layer: Widgets, Controllers/Providers]
        FeatureA --> Domain[Domain Layer: Entities, Use Cases, Repository Interfaces]
        FeatureA --> Data[Data Layer: Models, Data Sources, Repository Implementations]
        
        Data --> Domain
        Presentation --> Domain
    end

    subgraph Core Module
        CoreConfig[config: EnvConfig]
        CoreRouter[routing: GoRouter]
        CoreTheme[theme: AppTheme]
        CoreServices[services: NetworkService, StorageService, LoggingService, AnalyticsService]
    end

    subgraph Shared Module
        SharedWidgets[widgets: ResponsiveLayout, custom UI elements]
        SharedModels[models: common reusable models]
    end
```

### Decoupled Core Services
- **Environment Configuration**: Loaded dynamically from `.env` (secrets never hardcoded).
- **Network Layer**: Standardized `Dio` client with interceptors for tracing, timeouts, and custom error mapping (`DioException` -> custom `ServerException`/`NetworkException`).
- **Local Storage**: Three-tiered caching strategy:
  1. `SharedPreferences` for simple settings (e.g. active theme preference).
  2. `FlutterSecureStorage` for Keychain/Keystore-backed security (e.g. session tokens).
  3. `Hive` for NoSQL caching, encrypted automatically using secure keys.
- **Routing**: Declared reactively with `GoRouter` for deep-linking capabilities and smooth transitions.
- **Analytics & Logs**: Console logs decoupled through `LoggingService` (via `logger`) and structured tracker metrics via `AnalyticsService`.

---

## 📁 Directory Structure

```text
lib/
├── core/                       # Core system components (Singletons, services, configuration)
│   ├── config/                 # Env Config loaders (.env integrations)
│   ├── error/                  # Domain failures & Data exceptions
│   ├── routing/                # GoRouter route declarations
│   ├── services/               # API clients, local caching db initializers, telemetry/logging
│   └── theme/                  # Color configurations, styling rules, typography tokens
├── shared/                     # Cross-cutting code shared by multiple features
│   ├── models/                 # Reusable cross-feature models
│   ├── providers/              # Global Riverpod state providers
│   └── widgets/                # Reusable UI widgets (e.g. ResponsiveLayout helper)
├── features/                   # Feature-First modules
│   └── dashboard/              # Dashboard Feature
│       ├── data/               # Models (Freezed/Json), sources, repository implementations
│       ├── domain/             # Entities, Use Cases, Repository interfaces
│       └── presentation/       # UI screens, controllers/notifiers, custom widgets
├── l10n/                       # Localization arb template files
└── main.dart                   # Application initialization & bootstrapping entrypoint
```

---

## 🛠️ Main Libraries Used & Rationale

| Dependency | Purpose | Rationale |
| :--- | :--- | :--- |
| **`flutter_riverpod`** | State Management & DI | Unidirectional data flow, compile-time safety, easy testing overrides. |
| **`go_router`** | Routing & Navigation | Declarative navigation, deep linking, native support by Flutter team. |
| **`dio`** | HTTP Networking | Robust features including interceptors, FormData, global settings, cancellation. |
| **`freezed`** | Code Generation (Models) | Immutable data models, pattern matching, clean copyWith methods. |
| **`hive`** | Local NoSQL Cache | Lightweight, fast storage, support for native AES encryption. |
| **`flutter_secure_storage`** | Encrypted Storage | Keyring/Keystore access for sensitive tokens. |
| **`flutter_dotenv`** | Config Management | Decouples configuration parameters from compiled source code. |

---

## 🚀 Setup & Execution

### 1. Environment Configurations
Create `.env` file from the example:
```bash
cp .env.example .env
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run Code Generators
Generate localization files, Freezed models, and Riverpod annotations:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Code Formatting & Quality
Ensure code formatting and analyze checks pass cleanly:
```bash
dart format .
flutter analyze
```

### 5. Running Tests
Run unit, widget, and integration tests:
```bash
flutter test
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart
```
>>>>>>> 908d0d7 (initial commit)
