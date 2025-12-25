# JAM SDK Learning Repository

This is my **personal learning repository** for exploring and working with the JAM SDK (Just-in-Time Application Module SDK). This repository contains my own setup scripts for JAM development.

**Note:** This is a personal learning project. For the official JAM SDK setup script, please refer to the original repository.

## Purpose

This repository is for educational purposes - learning how to:
- Set up a JAM SDK development environment
- Build and deploy JAM services
- Understand the JAM ecosystem and architecture
- Experiment with JAM development tools

## What's Included

### Setup Script

The `jamsdk-preparation.sh` script automates the setup of a complete JAM SDK development environment:

1. **Rust Toolchain Setup**
   - Installs rustup, cargo, and rustc if not present
   - Automatically sources the Cargo environment

2. **Rust Nightly Configuration**
   - Removes problematic old nightly toolchains
   - Installs the latest Rust nightly with rust-src component
   - Verifies rust-src is available (required for PVM builds)

3. **Cargo Tools**
   - Installs cargo-clone for cloning crates

4. **JAM SDK CLI Tools**
   - `jam-pvm-build` - Builds JAM services for the PVM
   - `jamt` - JAM testing and development tool
   - `jamtop` - JAM monitoring and inspection tool

All tools are installed using the nightly Rust toolchain with locked dependencies to ensure compatibility.

**Note:** This script does not clone `jam-bootstrap-service`. If you need it, clone it separately from the official source using:
```bash
cargo clone jam-bootstrap-service
```

## Supported Platforms

- **macOS** (Intel and Apple Silicon)
- **Linux** (x86_64 and aarch64)

Windows is not currently supported.

## Requirements

- Internet connection
- `curl` command-line tool
- Administrator/sudo access (for installing Rust and tools)

## Credits & Acknowledgments

This setup script was inspired by the work of **Nikos** and the JAM SDK community. For the original setup script and official JAM SDK resources, please refer to:

- [Original JAM SDK Setup Repository](https://github.com/wirednkod/JAMSDK-prep) by Niko
- [JAM SDK Documentation](https://docs.jam.chain/)
- [Parity JAM Repository](https://github.com/paritytech/polkajam)
- [JAM Whitepaper](https://github.com/polkadot-fellows/RFCs/blob/main/text/0000-jam.md)

## Notes

- This script is safe to run multiple times
- It will skip installation of tools that are already present
- All installations use locked dependencies for reproducibility

## License

This is a **personal learning repository**. Use at your own discretion.

This repository is for educational purposes only. For production use, please refer to the official JAM SDK resources and Niko's original repository.
