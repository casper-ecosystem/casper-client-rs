# casper-client: local entrypoints aligned with .github/workflows/ci-casper-client-rs.yml

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c

# Prefer the repo target dir when agent shells inject a sandbox cache.
unexport CARGO_TARGET_DIR
unexport PLAYWRIGHT_BROWSERS_PATH

WASM_TARGET := wasm32-unknown-unknown
CARGO := cargo

.DEFAULT_GOAL := help

.PHONY: help prepare \
	build build-release build-wasm \
	check doc \
	format fmt-check lint clippy check-lint \
	test test-no-default \
	audit deny clean ci-check

help:
	@echo "casper-client Make targets"
	@echo ""
	@echo "  prepare       rustup $(WASM_TARGET)"
	@echo "  build         cargo build --all-targets"
	@echo "  build-release cargo build --release"
	@echo "  build-wasm    lib for wasm32, no default features"
	@echo "  check         cargo check --all-targets"
	@echo "  doc           cargo doc --no-deps"
	@echo "  format        cargo fmt"
	@echo "  fmt-check     cargo fmt -- --check"
	@echo "  clippy        clippy (default + no-default-features)"
	@echo "  lint          format + clippy"
	@echo "  check-lint    clippy + fmt-check (CI-style, no write)"
	@echo "  test          cargo test"
	@echo "  test-no-default  cargo test --no-default-features"
	@echo "  audit         cargo audit"
	@echo "  deny          cargo deny check"
	@echo "  ci-check      fmt-check + clippy + doc + test + build + build-wasm"
	@echo "  clean         cargo clean"

prepare:
	rustup target add $(WASM_TARGET)

build:
	$(CARGO) build --all-targets

build-release:
	$(CARGO) build --release

build-wasm: prepare
	$(CARGO) build --lib --target $(WASM_TARGET) --no-default-features

check:
	$(CARGO) check --all-targets

doc:
	$(CARGO) doc --no-deps

format:
	$(CARGO) fmt

fmt-check:
	$(CARGO) fmt -- --check

clippy:
	$(CARGO) clippy --all-targets -- -D warnings
	$(CARGO) clippy --all-targets --no-default-features -- -D warnings

lint: format clippy

check-lint: clippy fmt-check

test:
	$(CARGO) test

test-no-default:
	$(CARGO) test --no-default-features

audit:
	$(CARGO) audit

deny:
	$(CARGO) deny check

clean:
	$(CARGO) clean

# Mirrors ci-casper-client-rs.yml (audit/deny left optional; need cargo-audit / cargo-deny).
ci-check: fmt-check clippy doc test test-no-default build build-wasm
