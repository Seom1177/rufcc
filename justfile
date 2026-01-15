set shell := ["bash", "-eu", "-c"]

flutter-run:
  flutter run

codegen-watch:
  dart run build_runner watch

rinf-gen:
  rinf gen

rinf-gen-watch:
  rinf gen --watch

format:
  dart format .
  cargo fmt

dev:
  just -j 3 rinf-gen-watch codegen-watch flutter-run

default:
  just dev
