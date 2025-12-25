#!/usr/bin/env bash

# JAM SDK Complete Setup Script
# This script sets up a complete JAM SDK development environment
# including all tools and the jam-bootstrap-service in this repository

set -Eeuo pipefail

# ============================
# Helper Functions
# ============================

info() {
  echo "[INFO] $1"
}

warn() {
  echo "[WARN] $1"
}

error() {
  echo "[ERROR] $1"
  exit 1
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

ask_continue() {
  echo
  read -p "Continue with installation? [y/N]: " response
  if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
  fi
}

# ============================
# System Detection
# ============================

OS_NAME="$(uname -s)"
ARCH="$(uname -m)"

case "$OS_NAME" in
  Darwin)
    OS_TYPE="macOS"
    ;;
  Linux)
    OS_TYPE="Linux"
    ;;
  *)
    error "Unsupported OS: $OS_NAME"
    ;;
esac

# ============================
# Rust Installation
# ============================

install_rustup() {
  case "$OS_TYPE" in
    macOS|Linux)
      curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
      ;;
    *)
      error "Cannot install rustup on this OS"
      ;;
  esac
}

check_prerequisites() {
  case "$OS_TYPE" in
    macOS)
      if ! command_exists curl; then
        error "curl is required. Install via Xcode Command Line Tools."
      fi
      ;;
    Linux)
      if ! command_exists curl; then
        error "curl is required. Install using your package manager."
      fi
      ;;
  esac
}

# ============================
# Main Installation Flow
# ============================

echo "=============================================="
echo " JAM SDK Complete Setup"
echo "=============================================="
echo
echo "System detected:"
echo "  OS:           $OS_TYPE"
echo "  Kernel:       $OS_NAME"
echo "  Architecture: $ARCH"
echo
echo "This will install:"
echo "  • Rust toolchain (rustup, cargo, rustc)"
echo "  • Rust nightly with rust-src"
echo "  • Cargo tools (cargo-clone)"
echo "  • JAM CLI tools (jam-pvm-build, jamt, jamtop)"
echo
echo "Requirements: internet connection, curl"
echo
ask_continue

# ============================
# Step 1: Install Rust
# ============================

info "Checking Rust installation"

if ! command_exists rustup || ! command_exists cargo; then
  warn "Rust not found. Installing rustup..."

  check_prerequisites
  install_rustup

  if [ -f "$HOME/.cargo/env" ]; then
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
  else
    error "Rust installed but ~/.cargo/env missing"
  fi
fi

info "Rust toolchain ready"

# ============================
# Step 2: Clean Old Toolchains
# ============================

info "Cleaning up problematic old Rust toolchains"

case "$OS_TYPE" in
  macOS|Linux)
    # Remove only the problematic nightly (keep 2024-11-01 as jamt needs it)
    rustup toolchain uninstall nightly-2025-01-10 2>/dev/null || true
    rustup override unset 2>/dev/null || true
    ;;
esac

# ============================
# Step 3: Install Rust Nightly
# ============================

info "Installing Rust nightly toolchains"

case "$OS_TYPE" in
  macOS|Linux)
    # Install latest nightly for general use
    rustup toolchain install nightly -c rust-src
    
    # Install specific nightly-2024-11-01 that jamt requires
    info "Installing nightly-2024-11-01 (required for jamt)"
    rustup toolchain install nightly-2024-11-01 -c rust-src
    ;;
  *)
    error "Rust nightly not supported on this OS"
    ;;
esac

info "Verifying rust-src installation"
SYSROOT=$(rustup run nightly rustc --print sysroot)
if [ ! -d "$SYSROOT/lib/rustlib/src/rust/library" ]; then
  error "rust-src component missing - required for JAM builds"
fi

info "Latest Rust nightly version:"
rustup run nightly rustc --version

# ============================
# Step 4: Install cargo-clone
# ============================

info "Checking cargo-clone"

if ! command_exists cargo-clone; then
  info "Installing cargo-clone"
  cargo install cargo-clone --locked
else
  info "cargo-clone already installed"
fi

# ============================
# Step 5: Install JAM CLI Tools
# ============================

install_jam_tool() {
  local tool="$1"
  local nightly_version="${2:-nightly}"

  if command_exists "$tool"; then
    info "$tool already installed"
    return
  fi

  case "$OS_TYPE" in
    macOS|Linux)
      info "Installing $tool"
      cargo +"$nightly_version" install "$tool" --locked
      ;;
    *)
      error "Cannot install $tool on this OS"
      ;;
  esac
}

info "Installing JAM SDK CLI tools"
install_jam_tool jam-pvm-build
# jamt requires nightly-2024-11-01 specifically
install_jam_tool jamt nightly-2024-11-01
install_jam_tool jamtop

# ============================
# Completion
# ============================

echo
echo "=============================================="
echo " JAM SDK Setup Complete!"
echo "=============================================="
echo
echo "Everything is installed and ready."
echo
echo "Next steps:"
echo "  • Follow JAM SDK documentation to start building"
echo "  • Clone jam-bootstrap-service from the official repository if needed"
echo
