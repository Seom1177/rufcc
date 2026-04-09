# Using Rust Inside Flutter

This project leverages Flutter for GUI and Rust for the backend logic,
utilizing the capabilities of the
[Rinf](https://pub.dev/packages/rinf) framework.

To run and build this app, you need to have [Flutter SDK](https://docs.flutter.dev/get-started/install) and [Rust toolchain](https://www.rust-lang.org/tools/install) installed on your system.

## Flutter
You can use [fvm](https://fvm.app/documentation/getting-started/overview) and add this to your .bashrc

```sh
export PATH="/home/seom/fvm/bin:$PATH"
export PATH="$PATH:$HOME/fvm/default/bin"
```

You can check that your system is ready with the commands below.
Note that all the Flutter subcomponents should be installed.

```shell
rustc --version
flutter doctor
```

You also need to have the CLI tool for Rinf ready.

```shell
cargo install rinf_cli
```

## Add rinf to bash

```bash
echo 'export PATH="$PATH:$HOME/.cargo/bin"' >> ~/.bashrc
```

For detailed instructions on writing Rust and Flutter together,
please refer to Rinf's [documentation](https://rinf.cunarist.org).
