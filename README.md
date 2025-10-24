# Flutter MVVM Architecture Template

A clean, scalable Flutter project template following MVVM architecture pattern.

## 📁 Folder Structure

```
lib/
├── core/
│   ├── constants/      # App-wide constants
│   ├── errors/         # Error handling classes
│   ├── network/        # Network configuration
│   ├── routes/         # Navigation routes
│   ├── theme/          # App themes
│   └── utils/          # Utility functions
├── data/
│   ├── datasources/    # Local & Remote data sources
│   ├── models/         # Data models
│   └── repositories/   # Repository implementations
├── domain/
│   ├── entities/       # Business entities
│   ├── repositories/   # Repository interfaces
│   └── usecases/       # Business logic
├── presentation/
│   ├── viewmodels/     # ViewModels (state management)
│   ├── views/          # UI screens and widgets
│   └── common/         # Shared UI components
└── services/           # Third-party services

test/
├── unit/              # Unit tests
├── widget/            # Widget tests
└── integration/       # Integration tests
```

## 🏗️ Architecture Layers

### 1. Presentation Layer
- **Views**: UI components (Screens & Widgets)
- **ViewModels**: State management and business logic coordination

### 2. Domain Layer
- **Entities**: Business models
- **Use Cases**: Business logic operations
- **Repository Interfaces**: Contracts for data operations

### 3. Data Layer
- **Models**: Data transfer objects
- **Repositories**: Implementation of domain repositories
- **Data Sources**: Local (cache, database) and Remote (API) data sources

## 🚀 Getting Started

1. Clone this repository
2. Run `flutter pub get`
3. Start building your app!

## 📦 Recommended Packages

Add these to your `pubspec.yaml`:

```yaml
dependencies:
  # State Management
  provider: ^6.0.0
  
  # Network
  http: ^1.0.0
  dio: ^5.0.0
  
  # Local Storage
  shared_preferences: ^2.0.0
  hive: ^2.0.0
  
  # Dependency Injection
  get_it: ^7.0.0
  
  # Functional Programming
  dartz: ^0.10.0
  
  # JSON Serialization
  json_annotation: ^4.0.0

dev_dependencies:
  # Code Generation
  build_runner: ^2.0.0
  json_serializable: ^6.0.0
  
  # Testing
  mockito: ^5.0.0
```

## 🎯 Usage Guidelines

1. **Models vs Entities**: Models are for data transfer, Entities are for business logic
2. **Repository Pattern**: Use repositories to abstract data sources
3. **Use Cases**: Keep business logic in use cases, not in ViewModels
4. **ViewModels**: Handle state and coordinate between UI and domain layer
5. **Dependency Injection**: Use get_it or provider for dependency management

## 📝 License

This template is open source and available under the MIT License.
