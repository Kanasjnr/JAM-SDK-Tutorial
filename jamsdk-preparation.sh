#!/usr/bin/env bash

set -Eeuo pipefail

# ============================
# Helpers
# ============================

info()  { echo "[INFO] $1"; }
warn()  { echo "[WARN] $1"; }
error() { echo "[ERROR] $1"; exit 1; }

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

pause_for_approval() {
  echo
  read -p "Do you want to continue with the installation? [y/N]: " confirm
  if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Installation aborted by user."
    exit 0
  fi
}

# ============================
# OS Detection
# ============================

OS_NAME="$(uname -s)"
ARCH="$(uname -m)"

case "$OS_NAME" in
  Darwin) OS_FRIENDLY="macOS" ;;
  Linux)  OS_FRIENDLY="Linux" ;;
  *) error "Unsupported OS: $OS_NAME" ;;
esac

# ============================
# OS-specific helpers
# ============================

install_rustup() {
  case "$OS_FRIENDLY" in
    macOS|Linux)
      curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
      ;;
    *)
      error "Unsupported OS for rustup installation"
      ;;
  esac
}

ensure_prerequisites() {
  case "$OS_FRIENDLY" in
    macOS)
      if ! command_exists curl; then
        error "curl is required. Please install curl (usually via Xcode Command Line Tools)."
      fi
      ;;
    Linux)
      if ! command_exists curl; then
        error "curl is required. Please install curl using your system package manager."
      fi
      ;;
  esac
}

# ============================
# Intro
# ============================

echo "=============================================="
echo " JAM SDK Automated Installer"
echo "=============================================="
echo
echo "Detected system:"
echo "  OS:           $OS_FRIENDLY"
echo "  Kernel:       $OS_NAME"
echo "  Architecture: $ARCH"
echo
echo "This script will:"
echo
echo "  • Install rustup & cargo if missing"
echo "  • Remove stale JAM nightlies"
echo "  • Install latest nightly + rust-src"
echo "  • Install JAM CLI tooling"
echo "  • Clone jam-bootstrap-service"
echo
echo "Requires: internet connection, curl"
echo
pause_for_approval

# ============================
# Step 1: rustup & cargo
# ============================

info "Checking rustup and cargo"

if ! command_exists rustup || ! command_exists cargo; then
  warn "Rust toolchain not found. Installing rustup..."

  ensure_prerequisites
  install_rustup

  if [ -f "$HOME/.cargo/env" ]; then
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
  else
    error "Rust installed but ~/.cargo/env not found"
  fi
fi

info "rustup and cargo are available"

# ============================
# Step 2: Clean broken JAM toolchains
# ============================

info "Removing stale JAM nightlies (if present)"

case "$OS_FRIENDLY" in
  macOS|Linux)
    rustup toolchain uninstall nightly-2024-11-01 2>/dev/null || true
    rustup toolchain uninstall nightly-2025-01-10 2>/dev/null || true
    rustup override unset 2>/dev/null || true
    ;;
esac

# ============================
# Step 3: Install nightly + rust-src
# ============================

info "Installing latest nightly Rust toolchain with rust-src"
case "$OS_FRIENDLY" in
  macOS|Linux)
    rustup toolchain install nightly -c rust-src
    ;;
  *)
    error "Rust nightly installation not supported on this OS"
    ;;
esac

info "Verifying rust-src availability"
SYSROOT=$(rustup run nightly rustc --print sysroot)
test -d "$SYSROOT/lib/rustlib/src/rust/library" \
  || error "rust-src missing for nightly toolchain"

info "Using rustc:"
rustup run nightly rustc --version

# ============================
# Step 4: cargo-clone
# ============================

info "Checking cargo-clone"

if ! command_exists cargo-clone; then
  info "Installing cargo-clone"
  cargo install cargo-clone --locked
fi

# ============================
# Step 5: jam-bootstrap-service
# ============================

info "Checking jam-bootstrap-service repository"

if [ ! -d "jam-bootstrap-service" ]; then
  info "Cloning jam-bootstrap-service"
  cargo clone jam-bootstrap-service
else
  info "jam-bootstrap-service already exists"
fi

# ============================
# Step 6: JAM CLI tools
# ============================

install_jam_tool() {
  local bin="$1"
  local crate="$1"

  if command_exists "$bin"; then
    info "$bin already installed"
    return
  fi

  case "$OS_FRIENDLY" in
    macOS|Linux)
      info "Installing $bin"
      cargo +nightly install "$crate" --locked
      ;;
    *)
      error "Installing $bin is not supported on this OS"
      ;;
  esac
}

install_jam_tool jam-pvm-build
install_jam_tool jamt
install_jam_tool jamtop

# ============================
# Done
# ============================

echo
echo "=============================================="
echo " JAM SDK installation completed successfully"
echo "=============================================="
echo
echo "Next steps:"
echo "  cd jam-bootstrap-service"
echo "  Follow the JAM SDK documentation"
echo