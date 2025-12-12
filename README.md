# JAM SDK Automated Installer

This repository provides a script that installs the Parity JAM SDK tooling.

The script is designed to work around common issues encountered when installing JAM tooling, especially those related to Rust nightly compatibility, rust-src availability, and stale toolchains.

It is safe to run multiple times and suitable for developer machines, workshops, and academy environments.

---

## What this script does

The installer performs the following steps in order:

1. Detects the operating system (macOS or Linux)

2. Installs Rust using rustup if it is not already installed  
   - Installs rustup, cargo, and rustc  
   - Sources the Cargo environment automatically

3. Removes known stale JAM Rust toolchains  
   - Removes older pinned nightlies that are known to break JAM builds  
   - Clears any directory-level rustup overrides

4. Installs the latest Rust nightly toolchain  
   - Ensures the rust-src component is installed  
   - Verifies that rust-src is available (required for PVM builds)

5. Installs required Cargo tooling  
   - cargo-clone

6. Clones the jam-bootstrap-service repository  
   - Skips cloning if the directory already exists

7. Installs JAM CLI tooling using the nightly toolchain  
   - jam-pvm-build  
   - jamt  
   - jamtop  

All JAM tools are installed using the active nightly toolchain and Cargo.lock files to ensure compatibility with current JAM and polkavm dependencies.

---

## Supported platforms

- macOS (Intel and Apple Silicon)
- Linux (x86_64 and aarch64)

Windows is not currently supported.

---

## Usage

Clone the repository and run the installer:

```bash
./jamsdk-install.sh