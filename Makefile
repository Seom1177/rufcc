SHELL := /bin/bash
.PHONY: gen-watch format clean default

gen-watch:
	rinf gen --watch

format:
	dart format .
	cargo fmt

clean:
	cargo clean
	flutter clean

project-update:
	cargo clean
	flutter clean
	cargo update
	flutter pub get
