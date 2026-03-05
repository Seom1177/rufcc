# Flutter Architecture: Ruf Control Center

This project follows a **Feature-Oriented** architecture. The codebase is split into three top-level pillars: shared infrastructure (`core/`), platform-independent features (`features/`), and ASUS-specific hardware features (`asus/`).

---

## Directory Structure

```tree
lib/
├── core/
├── features/
├── vendor/
│   └── asus/
└── main.dart
```

---

## Architecture Pillars

### 1. `core/`

App-wide infrastructure, utilities, and shared components. Nothing here is feature-specific.

```tree
core/
├── config/          # Global constants and theme tokens
├── layout/          # MainLayout and structural shell widgets
├── routing/         # GoRouter setup, navigation cubit, route models
├── theme/           # ThemeCubit, ThemeState, app_theme_mapper
├── l10n/            # LocaleCubit, LocaleState, .arb translation files
├── services/        # window_header_service (GTK/headerbar management)
├── utils/           # color_utils, oem_utils and other generic helpers
└── widgets/         # Shared reusable UI components (ContainerRufcc, etc.)
```

**Key rule:** `theme` and `l10n` live in `core` because they are global state consumed across the entire app. The settings screen only provides the UI to change them — it does not own their state.

---

### 2. `features/`

Platform-independent functional modules. These work on any supported hardware.

```tree
features/
├── about/
│   └── view/
├── gpu/
│   └── view/
├── home/
│   └── view/
│       └── widgets/
├── power/             # Generic power management (e.g. display refresh rate)
│   └── view/
├── settings/
│   └── view/
│       └── widgets/   # accent_color_setting, theme_setting, language_setting, tray_setting
└── tray/
    └── cubit/         # Systray state management (Linux-only, but platform-generic)
```

---

### 3. `vendor/`

Hardware-specific features grouped by manufacturer. Mirrors the Rust `vendor/` structure for consistency across both sides of the codebase.

```tree
vendor/
└── asus/
    └── features/
        ├── anime_matrix/
        │   └── view/
        ├── armoury/
        │   └── view/
        ├── aura/
        │   └── view/
        ├── fan_curves/
        │   └── view/
        └── platform/            # Mirrors Rust vendor/asus/platform/
            ├── charge_limit/
            ├── epp_policy/
            ├── platform_profile/
            └── throttle_policy/
```

**Why `vendor/asus/` and not just `asus/`?** The Rust backend already uses this structure. Keeping both sides consistent eliminates mental translation when navigating between layers. Adding a second vendor in the future requires no structural refactoring — only a new sibling folder under `vendor/`.

**Why `platform` and not `power`?** These features map directly to `vendor/asus/platform/` in the Rust backend. Using the same name eliminates the mental translation between layers when navigating the codebase. `power` already exists in `features/` for generic display refresh rate management and is a different concept.

**Each feature communicates directly with its own Rinf signals** — there is no shared service layer. Features are independent because not all ASUS laptops support the same capabilities.

---

## State Management

The project uses **Cubit** (from the `flutter_bloc` package) as the primary state management solution.

### Cubit Pattern

Each feature with non-trivial state has a dedicated Cubit that:

- Listens to **Rinf** signal streams from the Rust backend
- Transforms raw Rust data using **mappers** before exposing it as state
- Exposes clean, typed state to the UI

```dart
class FanCubit extends Cubit<FanState> {
  final Stream<FanSignal> _fanStream;
  late final StreamSubscription _subscription;

  FanCubit(this._fanStream) : super(FanInitial()) {
    _subscription = _fanStream.listen(_onFanSignal);
  }

  void _onFanSignal(FanSignal signal) {
    emit(FanLoaded(FanMapper.fromSignal(signal)));
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
```

### Mappers

Mappers transform raw Rinf/Rust signals into Flutter-friendly models. They live within their feature:

```tree
features/fan/
└── mappers/
    └── fan_mapper.dart
```

Mappers are pure functions with no side effects. They are the only layer allowed to import Rinf-generated types.

### When to use Bloc instead of Cubit

Use `Bloc` only when you need stream-level event transformation: debouncing, throttling, or cancelling in-flight requests via `switchMap`. The concrete signal for this need is when you find yourself writing a manual `Timer` inside a Cubit to debounce user input.

---

## Feature Structure

Each feature follows a consistent internal layout:

```tree
<feature>/
├── cubit/
│   ├── <feature>_cubit.dart
│   └── <feature>_state.dart
├── mappers/
│   └── <feature>_mapper.dart    # only if Rinf signals are involved
├── view/
│   ├── widgets/
│   │   └── <widget>_setting.dart / <widget>_widget.dart
│   └── <feature>_screen.dart
└── service/                     # only if genuinely needed beyond Cubit scope
    └── <feature>_service.dart
```

Not all layers are required. Simple screens with no state don't need a Cubit. Features without Rinf signals don't need mappers.

---

## Naming Conventions

| Category | Suffix | Example | Location |
| :--- | :--- | :--- | :--- |
| **Screens** | `_screen.dart` | `fan_screen.dart` | `.../view/` |
| **Widgets** | `_setting.dart` / `_widget.dart` | `theme_setting.dart` | `.../view/widgets/` |
| **Cubits** | `_cubit.dart` / `_state.dart` | `fan_cubit.dart` | `.../cubit/` |
| **Mappers** | `_mapper.dart` | `fan_mapper.dart` | `.../mappers/` |
| **Services** | `_service.dart` | `window_header_service.dart` | `.../services/` |
| **Utils** | `_utils.dart` | `color_utils.dart` | `core/utils/` |

---

## Best Practices

**Thin screens.** Keep `_screen.dart` files as assemblers. Extract complex UI blocks into `widgets/`.

**Stateless where possible.** Favor `StatelessWidget` with `BlocBuilder` or `context.read` / `context.watch`. Use `StatefulWidget` only for transient local UI state (e.g. slider drag values before commit).

**Cubits don't know about widgets.** Cubits import nothing from Flutter's `widgets` package. They emit state; the UI reacts. If a Cubit needs to trigger navigation or show a dialog, it emits a state that the UI listens for.

**Mappers are the Rinf boundary.** For platform-independent features and hardware-specific features (`vendor/`), UI and Cubits can directly use Rinf-generated types to avoid over-engineering, mapping translations locally or via extensions.

**Hardware support inference.** Infer ASUS feature availability by checking if a signal has been received (`latestRustSignal != null`) rather than creating explicit capability signals. This reduces IPC overhead.
