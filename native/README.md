# Rust Crates

This folder contains Rust crates. Entry point of the Rust logic is the `hub` library crate. These crates are integrated and compiled into the Flutter app by the [Rinf](https://rinf.cunarist.org) framework.

- Do NOT change the name of the `hub` crate. Compilation presets expect the entry library crate to be located at `native/hub`.
- You CAN name crates other than `hub` as you want.

## Hub Crate Architecture

The `hub` crate follows a **Feature-Oriented** architecture. Instead of grouping files by their technical role (e.g., putting all actors in one folder), we group them by the functionality they provide.

### Directory Structure

The Rust source code is located at `native/hub/src/` and follows this layout:

```text
src/
├── <feature_name>/         <-- Enclosed feature (e.g., system, theme)
│   ├── mod.rs              <-- Module entry point and actor initialization
│   ├── actors.rs           <-- Actor implementations (state & message handling)
│   ├── signals.rs          <-- Rinf signals (Communication between Rust and Dart)
│   └── helper.rs           <-- Low-level logic (OS calls, CLI wrappers, providers)
│
├── vendor/                 <-- Hardware-specific functionalities
│   ├── generic/            <-- Cross-manufacturer modules (e.g., power modes, graphics)
│   └── <oem_name>/         <-- OEM-specific features (e.g., asus, dell, hp)
│       └── <sub_feature>/  <-- Sub-features follow the same {mod, actors, signals, helper} pattern
│
├── core/                   <-- Shared utilities, global constants, and common types
└── lib.rs                  <-- Crate root: Bootstraps and spawns all feature actors
```

### File Responsibilities

| File | Responsibility |
| :--- | :--- |
| **`mod.rs`** | Defines sub-modules and provides a `create_<feature>_actors()` function to spawn the feature's actors. |
| **`actors.rs`** | Implements the logic for `messages` based actors. Manages lifecycle and internal state. |
| **`signals.rs`** | Definitions of Rust structs that will be serialized and sent to Dart via Rinf. |
| **`helper.rs`** | Pure logic and system interaction. Contains functions that interact with the OS (e.g., reading `/sys/class/...` or wrapping `asusctl`). |

### Initialization Pattern

Every feature should ideally expose a `spawn()` function in its `mod.rs`. These are then called in `lib.rs` to keep the main entry point clean:

```rust
// Example in native/hub/src/lib.rs
use rinf::{dart_shutdown, write_interface};
use tokio::spawn;
use crate::{
    core::{enums::OEM, helper::get_vendor},
    system::create_system_actors,
    theme::create_theme_actors,
    vendor::asus::create_asus_actors,
};

write_interface!();

#[tokio::main(flavor = "current_thread")]
async fn main() {
    spawn(async move {
        create_system_actors().await;
        create_theme_actors().await;

        // Load OEM-specific actors based on detected hardware
        let oem = get_vendor().oem;
        if oem == OEM::Asus {
            create_asus_actors().await;
        }
    });

    dart_shutdown().await;
}
```

