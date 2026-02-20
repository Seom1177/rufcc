# Flutter Architecture: Ruf Control Center

This project follows a **Feature-Oriented** architecture on the Flutter side, mirroring the structure of the Rust backend. This ensures a consistent developer experience, simplifies navigation between layers, and makes the codebase highly maintainable and decoupled.

---

## Architecture Pillars

The `lib/` directory is organized into three main pillars:

### 1. `core/`

App-wide configuration, utilities, and shared structural components.

- `core/routing/`: Navigation setup using `GoRouter`.
- `core/widgets/`: Shared, reusable UI components that are not specific to any feature (e.g., `MainLayout`, `ContainerRufcc`).
- `core/utils/`: Generic utilities (e.g., `color_utils.dart`).
- `core/config/`: Global constants and theme tokens.

### 2. `features/`

Functional modules that are platform-independent or common.

- `features/<name>/presentation/`: UI layer (Screens and sub-widgets).
- `features/<name>/service/`: Logic layer (Singletons managing Rinf signals and persistence).

### 3. `vendor/`

The "Hardware Adaptation Layer". Mirrors the Rust `vendor` folder.

- `vendor/<oem>/features/<name>/`: Hardware-specific features (e.g., Asus Fan Curves, Power Profiles).
- Follows the same `presentation/` and `service/` structure as common features.

---

## The Service Pattern (Singleton)

To decouple the UI from the **Rinf** signal layer, we use the **Service Pattern**. Every major feature has a dedicated singleton service.

### Key Responsibilities

- **Encapsulation**: UI widgets never import Rinf signals directly. They talk to the Service.
- **State Persistence**: Services handle reading/writing to `SharedPreferences`.
- **Signal Bridging**: Services convert raw Rust data into Flutter-friendly streams or models.
- **Resource Management**: Centralizes refresh timers and background polling.

### Implementation Pattern

```dart
class AsusXXXService {
  AsusXXXService._internal(); // Private constructor
  factory AsusXXXService() => _instance; // Factory for singleton
  static final AsusXXXService _instance = AsusXXXService._internal();
  
  // Streams for the UI to consume via StreamBuilder
  Stream<DataSignal> get dataStream => ...;
}
```

---

## State & Reactivity

- **Reactive UI**: We use `StreamBuilder` in the presentation layer. It listens to the Service's streams, ensuring the UI is always in sync with the hardware state (Rust).
- **Initialization**: Services often have an `init()` or `refreshAll()` method called once when a screen is mounted (via `initState`).
- **Rebuild Keys**: When localizations or complex states change, we use `ValueKey` on widgets (like Dropdowns) to force a clean rebuild and refresh internal labels.

---

## Naming & File Conventions

| Category | Suffix | Example | Location |
| :--- | :--- | :--- | :--- |
| **Screens** | `_screen.dart` | `fan_screen.dart` | `.../presentation/` |
| **Widgets** | `_setting.dart` / `_widget.dart` | `theme_setting.dart` | `.../presentation/widgets/` |
| **Services** | `_service.dart` | `asus_fan_service.dart` | `.../service/` |
| **Utils** | `_utils.dart` | `color_utils.dart` | `lib/core/utils/` |

---

## Best Practices

1. **Thin Screens**: Keep `_screen.dart` files as assemblers. Extract complex UI blocks to `widgets/`.
2. **Stateless where possible**: Favor `StatelessWidget` combined with `StreamBuilder` from a Service. Only use `StatefulWidget` for temporary local UI state (e.g., Slider drag values).
3. **Rust Inference**: Infer hardware support by checking if a signal has been received (`latestRustSignal != null`) instead of creating explicit "supported" signals, reducing IPC overhead.
