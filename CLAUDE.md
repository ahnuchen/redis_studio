# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Essential Commands
```bash
# Install dependencies
flutter pub get

# Run the application (macOS desktop)
flutter run -d macos

# Run analysis
flutter analyze

# Run tests
flutter test

# Build for release
flutter build macos --release

# Generate localization files
flutter gen-l10n

# Run build runner for code generation
flutter pub run build_runner build
```

### Code Quality
```bash
# Format code
flutter format .

# Check for issues
flutter analyze --fatal-infos

# Run linter
flutter pub run flutter_lints
```

## Architecture Overview

Redis Studio is a Flutter desktop application for Redis database management, built with Fluent UI and using Riverpod for state management.

### Core Architecture

**State Management**: Uses Riverpod with a centralized provider system in `lib/core/providers/providers.dart`. Key providers include:
- `redisConnectionProvider`: Manages Redis connections and current connection state
- `themeProvider`: Handles light/dark theme switching
- `languageProvider`: Manages internationalization
- `redisServiceProvider`: Provides Redis service instances

**Service Layer**: Core business logic is organized in `lib/core/services/`:
- `RedisService`: Core Redis operations and data fetching
- `SentinelService`: Redis Sentinel connection management
- `MemoryAnalysisService`: Memory usage analysis and statistics
- `DataViewerService`: Data type-specific viewing and formatting

**UI Architecture**: Built with Fluent UI components, featuring:
- Split-view layout for key browsing and data viewing
- Tabbed interface for multiple key operations
- Tree view for hierarchical key navigation
- Responsive design with `flutter_screenutil`

### Key Components

**Main Layout** (`lib/widgets/main_layout.dart`):
- Navigation pane with different views (Keys, Console, Monitor, etc.)
- Split-view layout with resizable panes
- Connection status and management integration

**Key Management** (`lib/widgets/key_tree_view.dart`):
- Tree-based key browser with custom separators
- Search and filtering capabilities
- Loading states and empty state handling

**Data Viewers** (`lib/widgets/data_viewer_*.dart`):
- Type-specific viewers for all Redis data types
- Support for Redis Streams and RedisJSON
- Hex, binary, and serialization format viewers

### Internationalization

The app uses Flutter's built-in localization with generated files in `lib/l10n/`. The main localization wrapper is in `lib/core/localization/app_localizations.dart`. All user-facing text should use the localization system.

### Data Models

Key models are in `lib/models/`:
- `RedisConnection`: Connection state and configuration
- `RedisKey`: Key metadata and type information
- `ConnectionConfig`: Connection configuration settings
- `RedisStream`: Stream data structures and operations

## Development Guidelines

### State Management Patterns
- Use Riverpod providers for all state management
- Prefer `StateNotifierProvider` for complex state logic
- Use `Provider` for simple service injection
- Always handle loading states and error cases

### UI Component Development
- Follow Fluent UI design patterns
- Use `FluentTheme` for consistent styling
- Implement loading states for async operations
- Use `ProgressRing` for loading indicators
- Follow the established widget hierarchy and naming conventions

### Redis Operations
- Always use the `RedisService` layer, don't create direct Redis connections
- Handle connection errors gracefully
- Implement proper cleanup in dispose methods
- Use the connection state provider to manage connection lifecycle

### Localization
- Always use `AppLocalizations.of(context)!` for text
- Add new strings to the appropriate localization files
- Use parameterized strings for dynamic content
- Test both English and Chinese interfaces

### Error Handling
- Use try-catch blocks for all async operations
- Show user-friendly error messages via `ContentDialog`
- Log technical errors for debugging
- Implement proper error boundaries

### Testing
- Write widget tests for complex UI components
- Test provider logic with mock services
- Use `flutter_test` and `mocktail` for mocking
- Test error scenarios and edge cases

## File Structure Conventions

```
lib/
├── core/                    # Core business logic
│   ├── providers/          # Riverpod providers
│   ├── services/           # Business services
│   └── localization/       # i18n setup
├── models/                 # Data models
├── pages/                  # Full-page screens
├── widgets/                # Reusable UI components
│   ├── treeview/          # Custom tree view widget
│   └── *.dart             # Other widgets
└── main.dart              # App entry point
```

## Platform-Specific Considerations

This is a macOS desktop application. When developing:
- Test on macOS target only (`flutter run -d macos`)
- Consider window management and desktop interactions
- Use native macOS dialogs and patterns where appropriate
- Handle window resizing and responsive layouts

## Performance Considerations

- Use pagination for large key sets
- Implement virtual scrolling for long lists
- Cache frequently accessed data
- Use efficient data structures for large datasets
- Monitor memory usage with the built-in memory analysis tools