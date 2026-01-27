SHELL := /bin/bash
.PHONY: flutter-run codegen-watch rinf-gen rinf-gen-watch format dev default

flutter-run:
	flutter run

codegen-watch:
	dart run build_runner watch

rinf-gen:
	rinf gen

gen-watch:
	rinf gen --watch

format:
	dart format .
	cargo fmt
