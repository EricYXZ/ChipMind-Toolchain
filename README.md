# ChipMind Toolchain

[![Latest toolchain release](https://img.shields.io/github/v/release/EricYXZ/ChipMind-Toolchain)](https://github.com/EricYXZ/ChipMind-Toolchain/releases/latest)
[![Repository documentation: MIT](https://img.shields.io/badge/docs%20license-MIT-blue)](LICENSE)

[English](README.en.md) · [工具链发布](https://github.com/EricYXZ/ChipMind-Toolchain/releases) · [第三方许可与来源](THIRD_PARTY_NOTICES.md)

ChipMind Toolchain 由 ChipMind Agentic EDA 项目维护，为桌面应用的首次启动及 SSH 远端运行提供公开的签名工具链。桌面应用安装包由应用仓库单独分发，协作者使用有权限的 GitHub 账号下载。

## 云服务器一键部署

在可使用 sudo 的 Ubuntu Server 26.04 LTS x86_64 实例上运行以下命令。脚本安装 Docker 及系统依赖，从 Docker Hub 拉取 ORFS、仿真工具和 KLayout 运行环境。Nangate45 typical 和 FreePDK45 规则随 ORFS 镜像提供。服务器沿用现有 SSH 服务和密钥。

```bash
curl -fsSL https://raw.githubusercontent.com/EricYXZ/ChipMind-Toolchain/main/cloud/deploy.sh | sudo bash -s -- --ssh-user "$USER"
```

部署脚本按固定摘要拉取两张执行镜像，并校验 KLayout 组件的 SHA-256。它会把指定账号加入 Docker 组，该组具有主机管理员权限。重新登录 SSH 后，在工作台中选择 SSH 后端，填写已验证主机指纹的 SSH 别名和远程工作目录。部署时需要访问 Docker Hub 和 Ubuntu APT 软件源。

```bash
docker pull docker.io/ericyexuanzhe/chipmind-toolchain:orfs-v1.10.14
docker pull docker.io/ericyexuanzhe/chipmind-toolchain:simulation-v1.10.14
```

[v1.10.10 QCOW2 / legacy](docs/releases/v1.10.10-cloud.md)

## 安装与平台

从[应用发布页](https://github.com/EricYXZ/ChipMind-Agent/releases)下载对应平台的在线安装包。新版安装器按签名清单验证完整 OCI 组件，并拉取锁定的执行镜像。v1.10.14 及更早的已发行安装器继续使用兼容分卷。

| 平台 | 首次启动配置 |
| --- | --- |
| Windows 11 x64 | 检查 WSL2，导入 ChipMind 管理的 Linux 环境及 EDA 容器镜像。首次启用 WSL2 时可能需要系统授权和重启。 |
| Ubuntu 26.04 LTS Desktop x64 | 根据系统提示完成依赖安装，再配置应用管理的 rootless Docker 和 EDA 容器镜像。 |

v1.10.10 的桌面清单对应上述两个平台。共享的 EDA 镜像包含 ORFS 实现与仿真环境。ChipMind 的默认工艺为 Nangate45 / FreePDK45，也可选择 SKY130HD 或 GF180MCU-C。使用范围和工艺条件见应用文档及组件许可。 [v1.9.6 组件清单](docs/releases/v1.9.6.md)

## 版本与完整性 (历史分卷)

- 以已安装的应用版本为准。例如应用 v1.10.10 使用工具链标签 `v1.10.10`，按平台读取 `toolchain-windows-x64.json` 或 `toolchain-linux-x64.json`。
- 在使用分卷前，通过应用验证签名清单。如果需要定位下载问题，可对照清单中同名分卷的字节数和 SHA-256。Windows 使用 `Get-FileHash -Algorithm SHA256`，Linux 使用 `sha256sum`。
- 部分分卷由各平台共享。安装与恢复都由应用根据清单选择所需文件。

## 许可与支持

本仓库自有文档采用 MIT 许可证。发布资产里的工具、Linux 软件包、PDK、规则和其他第三方组件各自沿用其版权和许可条款。组件级来源及对应源码的核对状态见[第三方声明](THIRD_PARTY_NOTICES.md)。

协作者可通过项目协作渠道反馈下载或校验问题，并附应用版本、操作系统、资产名称和脱敏后的错误。安全问题请参阅[安全策略](SECURITY.md)。文档贡献见[贡献说明](CONTRIBUTING.md)。

维护者可以在已登录 Docker Hub 的发布机上运行 `registry/publish.py`。使用 GitHub Actions 发布时，在本仓库配置具有目标仓库写权限的 `DOCKERHUB_USERNAME` 和 `DOCKERHUB_TOKEN` Secrets。
