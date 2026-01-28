# Flutter Architecture

This project follows a **Feature-Oriented** architecture on the Flutter side, mirroring the structure of the Rust backend. This ensures a consistent developer experience and makes the codebase easier to scale and maintain.

## Directory Structure

The `lib/` directory is organized into three main pillars:

### 1. `core/`
Contains app-wide configuration, utilities, and shared structural components.
- `core/config/`: Global constants, theme data, and styling tokens.
- `core/routing/`: Navigation setup using `GoRouter` and route definitions.
- `core/services/`: Singleton-like services (e.g., `OEMService` for hardware detection).
- `core/widgets/`: Shared, reusable UI components that are not specific to any feature (e.g., `MainLayout`).

### 2. `features/`
Contains functional modules that are platform-independent. Each feature is self-contained.
- `features/<feature_name>/presentation/`: UI layer for the feature.
    - `..._screen.dart`: The main entry point for the feature's UI. It should be kept lean.
    - `widgets/`: Feature-specific components extracted to keep the screen file concise and maintainable.
- `features/<feature_name>/logic/`: (Future exploration) Application logic, state management (e.g., BLoC, Providers), or controllers.

### 3. `vendor/`
Mirrors the Rust `vendor` folder. Contains UI and logic specific to hardware manufacturers.
- `vendor/<oem_name>/features/`: Features that only exist for specific hardware (e.g., Asus AniMe Matrix).

---

## Naming Conventions

To keep the project searchable and consistent, we follow these naming rules:

| Category | Suffix | Example |
| :--- | :--- | :--- |
| Screens | `_screen.dart` | `home_screen.dart` |
| Feature Widgets | `_widget.dart` | `settings_theme_widget.dart` |
| Services | `_service.dart` | `oem_service.dart` |
| Routing Logic | `_helper.dart` | `routes_helper.dart` |

---

## Integration with Rust (Rinf)

The communication between Dart and Rust is handled via **Rinf**.
- **Signals**: Located in `lib/src/bindings/signals/`. These are automatically generated.
- **Handlers**: Use `StreamBuilder` or dedicated handlers in the presentation layer to react to Rust state changes.
