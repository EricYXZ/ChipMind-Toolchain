# Third-party notices / 第三方许可声明

The [MIT License](LICENSE) applies to this repository's original documentation. Release assets contain components with separate copyright, license and trademark terms. Retain each component's applicable license text and notices when sharing or modifying those components.

本仓库自有文档适用 [MIT 许可证](LICENSE)。发布资产中的第三方组件分别适用各自的版权、许可和商标条款。再分发或修改组件时，应保留其适用的许可证正文与版权声明。

## Upstream references / 上游来源

| Component / 组件 | Source and license / 来源与许可 |
| --- | --- |
| Windows Subsystem for Linux (WSL) | Microsoft installer from [WSL 3.0.5](https://github.com/microsoft/WSL/releases/tag/3.0.5). Consult the matching [WSL license](https://github.com/microsoft/WSL/blob/3.0.5/LICENSE), [third-party notices](https://github.com/microsoft/WSL/blob/3.0.5/NOTICE.txt) and [WSL Linux kernel repository](https://github.com/microsoft/WSL2-Linux-Kernel) for the materials they cover. |
| Ubuntu-based WSL filesystem and Ubuntu system packages | [Canonical WSL images](https://cloud-images.ubuntu.com/wsl/releases/) and the [Ubuntu package archive](https://archive.ubuntu.com/ubuntu/). Refer to the release package versions, `/usr/share/doc/<package>/copyright`, [Ubuntu source package index](https://launchpad.net/ubuntu/+source) and [Canonical intellectual property policy](https://canonical.com/legal/intellectual-property-policy). |
| Docker engine and Linux runtime components | Refer to the Ubuntu source packages [docker.io](https://launchpad.net/ubuntu/+source/docker.io), [containerd](https://launchpad.net/ubuntu/+source/containerd) and [runc](https://launchpad.net/ubuntu/+source/runc). The Ubuntu runtime archive contains package copyright files under `licenses/`. The rootless startup script comes from [Moby](https://github.com/moby/moby). |
| OpenROAD Flow Scripts (ORFS) and OpenROAD | ORFS build and run scripts use [BSD 3-Clause](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/blob/master/LICENSE_BUILD_RUN_SCRIPTS). [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD) and the bundled tools and platforms publish their own notices. |
| Yosys and simulation tools | [Yosys](https://github.com/YosysHQ/yosys) uses ISC for its own source. The simulation image also installs distribution packages for [Icarus Verilog](https://github.com/steveicarus/iverilog) and [Verilator](https://github.com/verilator/verilator). See the notices for each packaged revision and its dependencies. |
| KLayout | [Upstream KLayout revision](https://github.com/KLayout/klayout/tree/e71272c3b178105bd2a2f25af54673a7af7ed60d) used for the separate LVS runtime. The Ubuntu runtime archive includes the retained KLayout GPLv3 license text and copyright file in `licenses/`. The v1.9.6 inventory identifies the downstream patch. |
| Nangate45 / FreePDK45 | See the standard-cell library and rule notices in the [ORFS Nangate45 platform](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/tree/master/flow/platforms/nangate45). Use the license shipped with each library or deck. |
| SKY130HD and GF180MCU-C | The upstream [SkyWater SKY130 PDK](https://github.com/google/skywater-pdk/blob/main/LICENSE) and [GF180MCU PDK](https://github.com/google/gf180mcu-pdk/blob/main/LICENSE) use Apache-2.0. The ORFS platform directories carry the notices for the platform files, standard-cell libraries and verification decks included in the image. |

## Cloud image v1.10.10 / 云镜像 v1.10.10

The cloud image uses [Ubuntu Server cloud images](https://cloud-images.ubuntu.com/releases/resolute/release/). The [installed package inventory](docs/releases/v1.10.10-cloud-ubuntu-packages.tsv) records binary and source package versions. Use the [Ubuntu package archive](https://archive.ubuntu.com/ubuntu/) or [Ubuntu source package index](https://launchpad.net/ubuntu/+source) to find the sources for those versions. The cloud image retains Ubuntu package copyright notices in `/usr/share/doc`. The [KLayout source information](sources/klayout/0.30.12-chipmind.1/) links the locked upstream revision and provides the downstream patch, build script, and license notices.

云镜像以官方 Ubuntu Server 云镜像为基础。[软件包清单](docs/releases/v1.10.10-cloud-ubuntu-packages.tsv)记录二进制和源码包版本，可通过上述 Ubuntu 软件包归档和源码索引查询。镜像保留了系统软件包的版权文件。[KLayout 源码说明](sources/klayout/0.30.12-chipmind.1/)提供固定的上游提交、下游补丁、构建脚本和许可说明。

## Corresponding source status / 对应源码状态

The [v1.9.6 inventory](docs/releases/v1.9.6.md) identifies the released volumes, image identities and patched KLayout build. A public location containing the exact KLayout patch and build instructions has yet to be recorded for these binaries. The release also needs a complete mapping from binary package and image contents to their exact source, notices, and applicable redistribution terms. Upstream project references identify the components while those release-specific records are being completed. [GNU guidance on corresponding source](https://www.gnu.org/licenses/gpl-faq.html#SourceAndBinaryOnDifferentSites)

[v1.9.6 组件清单](docs/releases/v1.9.6.md)记录了分卷、镜像摘要和修改过的 KLayout 构建。该版本的公开记录仍需补齐 KLayout 对应补丁与构建说明，以及二进制软件包和镜像内容对应的确切源码、版权声明与再分发条款。表中的上游链接用于定位组件。
