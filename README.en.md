# ChipMind Toolchain

[![Latest toolchain release](https://img.shields.io/github/v/release/EricYXZ/ChipMind-Toolchain)](https://github.com/EricYXZ/ChipMind-Toolchain/releases/latest)
[![Repository documentation: MIT](https://img.shields.io/badge/docs%20license-MIT-blue)](LICENSE)

[简体中文](README.md) · [Toolchain releases](https://github.com/EricYXZ/ChipMind-Toolchain/releases) · [Third-party licenses and sources](THIRD_PARTY_NOTICES.md)

The ChipMind Agentic EDA project maintains this public mirror of signed runtime and EDA toolchain volumes for desktop first launch and remote execution over SSH. The application repository distributes the desktop installers separately. Collaborators download them using a GitHub account with repository access.

## One-command cloud deployment

On an Ubuntu Server 26.04 LTS x86_64 instance with sudo, run the command below. It installs host dependencies and Docker, pulls the ORFS, simulation and KLayout environments from Docker Hub, and uses the host’s existing SSH server and keys. The ORFS image includes Nangate45 typical and FreePDK45 rules.

```bash
curl -fsSL https://raw.githubusercontent.com/EricYXZ/ChipMind-Toolchain/main/cloud/deploy.sh | sudo bash -s -- --ssh-user "$USER"
```

The script pulls both execution images by digest and verifies the SHA-256 of the KLayout component. It grants the selected user Docker group membership, which provides host administrator privileges. Reconnect over SSH, select the SSH backend in the workbench, and enter a host-key-verified SSH alias and a remote workspace. The server needs access to Docker Hub and an Ubuntu APT mirror.

```bash
docker pull docker.io/ericyexuanzhe/chipmind-toolchain:orfs-v1.10.14
docker pull docker.io/ericyexuanzhe/chipmind-toolchain:simulation-v1.10.14
```

[v1.10.10 QCOW2 / legacy](docs/releases/v1.10.10-cloud.md)

## Installation and platforms

Download the online installer for your platform from the [application releases](https://github.com/EricYXZ/ChipMind-Agent/releases). On first launch, the app selects a manifest for its version and architecture, validates the manifest signature and each volume's SHA-256 digest, and configures the environment.

| Platform | First-launch setup |
| --- | --- |
| Windows 11 x64 | Checks WSL2 and imports the managed Linux environment and EDA container images. Enabling WSL2 for the first time may require system authorization and a reboot. |
| Ubuntu 26.04 LTS Desktop x64 | Installs system dependencies with authorization when prompted, then sets up the managed rootless Docker engine and EDA container images. |

The v1.10.10 desktop manifests cover these two platforms. The shared EDA archive provides ORFS implementation and simulation. ChipMind defaults to Nangate45 / FreePDK45 and also offers SKY130HD and GF180MCU-C. The application documentation and component licenses describe the supported workflows and PDK conditions. [v1.9.6 component inventory](docs/releases/v1.9.6.md)

## Versions and integrity (legacy volumes)

- Use the installed application version to select a release. For example, application v1.10.10 uses toolchain tag `v1.10.10` and selects `toolchain-windows-x64.json` or `toolchain-linux-x64.json` for its platform.
- Use the app to validate the signed manifest before using a volume. To troubleshoot a download, compare the matching volume's byte count and SHA-256 in the manifest using `Get-FileHash -Algorithm SHA256` on Windows or `sha256sum` on Linux.
- Some volumes are shared between platforms. The app uses the manifest to select files for installation and recovery.

## Licensing and support

The original documentation in this repository is under the MIT License. Tools, Linux packages, PDKs, rules and other third-party components in release assets retain their respective copyright and license terms. See the [third-party notices](THIRD_PARTY_NOTICES.md) for component provenance and corresponding-source status.

Collaborators can report download or verification problems through the project's collaboration channel. Include the app version, operating system, asset name and a redacted error message. See the [security policy](SECURITY.md) for security reports and the [contribution guide](CONTRIBUTING.md) for documentation changes.

Maintainers can run `registry/publish.py` on a release station signed in to Docker Hub. For GitHub Actions publication, configure the repository secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` with write access to the target image repository.
