SHELL := /bin/bash
.PHONY: flutter-run codegen-watch rinf-gen rinf-gen-watch format dev default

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

# Nota: make no soporta ejecución paralela como 'just -j'
# Usa 'make -j3 rinf-gen-watch codegen-watch flutter-run' para ejecutar en paralelo
dev:
	$(MAKE) -j3 rinf-gen-watch codegen-watch flutter-run

default: dev
