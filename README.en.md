# ChipMind Toolchain

[![Latest toolchain release](https://img.shields.io/github/v/release/EricYXZ/ChipMind-Toolchain)](https://github.com/EricYXZ/ChipMind-Toolchain/releases/latest)
[![Repository documentation: MIT](https://img.shields.io/badge/docs%20license-MIT-blue)](LICENSE)

[简体中文](README.md) · [Toolchain releases](https://github.com/EricYXZ/ChipMind-Toolchain/releases) · [Third-party licenses and sources](THIRD_PARTY_NOTICES.md)

The ChipMind Agentic EDA project maintains this public mirror of signed runtime and EDA toolchain volumes for desktop first launch and remote execution over SSH. The application repository distributes the desktop installers separately. Collaborators download them using a GitHub account with repository access.

## One-command cloud deployment

On an existing **Ubuntu 26.04 LTS Server x64** machine, run this line from a sudo-capable SSH account. The script installs host dependencies, downloads and verifies signed toolchain volumes, and prepares ORFS, OpenROAD, Yosys, Icarus Verilog, KLayout, and Nangate45. The selected account joins the local Docker group, which grants host administrator-equivalent access. Reconnect to SSH after the installation.

```bash
curl -fsSLO https://github.com/EricYXZ/ChipMind-Toolchain/releases/download/v1.10.10/deploy-cloud.sh && sudo bash ./deploy-cloud.sh --ssh-user "$USER"
```

## Image for a new cloud server

Download all **five QCOW2 parts** and both SHA-256 checksum files. Verify the parts, join them, and check the resulting image in the same directory. [v1.10.10 release](https://github.com/EricYXZ/ChipMind-Toolchain/releases/tag/v1.10.10)

```bash
image=ChipMind-Toolchain-1.10.10-ubuntu-26.04-amd64.qcow2
sha256sum -c "$image.parts.sha256" &&
  cat "$image".part00[1-5] > "$image" &&
  sha256sum -c "$image.sha256"
```

Import the resulting QCOW2 into a platform that supports custom images and cloud-init. Create an x86_64 instance and inject your SSH public key. The default login is `ubuntu` and the remote workspace is `/home/ubuntu/chipmind-workspace`. In the ChipMind Workbench runtime settings, choose **SSH server**, enter your OpenSSH alias and remote workspace, and test the connection. [Image details and qualification](docs/releases/v1.10.10-cloud.md)

## Installation and platforms

Download the online installer for your platform from the [application releases](https://github.com/EricYXZ/ChipMind-Agent/releases). On first launch, the app selects a manifest for its version and architecture, validates the manifest signature and each volume's SHA-256 digest, and configures the environment.

| Platform | First-launch setup |
| --- | --- |
| Windows 11 x64 | Checks WSL2 and imports the managed Linux environment and EDA container images. Enabling WSL2 for the first time may require system authorization and a reboot. |
| Ubuntu 26.04 LTS Desktop x64 | Installs system dependencies with authorization when prompted, then sets up the managed rootless Docker engine and EDA container images. |

The v1.10.10 desktop manifests cover these two platforms. The shared EDA archive provides ORFS implementation and simulation. ChipMind defaults to Nangate45 / FreePDK45 and also offers SKY130HD and GF180MCU-C. The application documentation and component licenses describe the supported workflows and PDK conditions. [v1.9.6 component inventory](docs/releases/v1.9.6.md)

## Versions and integrity

- Use the installed application version to select a release. For example, application v1.10.10 uses toolchain tag `v1.10.10` and selects `toolchain-windows-x64.json` or `toolchain-linux-x64.json` for its platform.
- Use the app to validate the signed manifest before using a volume. To troubleshoot a download, compare the matching volume's byte count and SHA-256 in the manifest using `Get-FileHash -Algorithm SHA256` on Windows or `sha256sum` on Linux.
- Some volumes are shared between platforms. The app uses the manifest to select files for installation and recovery.

## Licensing and support

The original documentation in this repository is under the MIT License. Tools, Linux packages, PDKs, rules and other third-party components in release assets retain their respective copyright and license terms. See the [third-party notices](THIRD_PARTY_NOTICES.md) for component provenance and corresponding-source status.

Collaborators can report download or verification problems through the project's collaboration channel. Include the app version, operating system, asset name and a redacted error message. See the [security policy](SECURITY.md) for security reports and the [contribution guide](CONTRIBUTING.md) for documentation changes.
