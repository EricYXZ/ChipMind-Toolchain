# ChipMind Toolchain

[![Latest toolchain release](https://img.shields.io/github/v/release/EricYXZ/ChipMind-Toolchain)](https://github.com/EricYXZ/ChipMind-Toolchain/releases/latest)
[![Repository documentation: MIT](https://img.shields.io/badge/docs%20license-MIT-blue)](LICENSE)

[English](README.en.md) · [工具链发布](https://github.com/EricYXZ/ChipMind-Toolchain/releases) · [第三方许可与来源](THIRD_PARTY_NOTICES.md)

ChipMind Toolchain 由 ChipMind Agentic EDA 项目维护，为桌面应用的首次启动及 SSH 远端运行提供公开的签名工具链。桌面应用安装包由应用仓库单独分发，协作者使用有权限的 GitHub 账号下载。

## 云服务器一键部署

在已有的 **Ubuntu 26.04 LTS Server x64** 上，以有 sudo 权限的 SSH 账号运行下面这一行。脚本安装系统依赖，下载并验证签名工具链分卷，准备 ORFS、OpenROAD、Yosys、Icarus Verilog、KLayout 和 Nangate45 工艺环境。指定的账号会加入本机 Docker 组，该组具备主机管理员级权限。安装完成后请重新登录 SSH。

```bash
curl -fsSLO https://github.com/EricYXZ/ChipMind-Toolchain/releases/download/v1.10.10/deploy-cloud.sh && sudo bash ./deploy-cloud.sh --ssh-user "$USER"
```

## 新建云服务器镜像

从发行页下载 QCOW2 的 **5 个分卷**及两份 SHA-256 校验单。在同一目录内校验分卷、合并镜像并校验合并后的文件。 [v1.10.10 发行页](https://github.com/EricYXZ/ChipMind-Toolchain/releases/tag/v1.10.10)

```bash
image=ChipMind-Toolchain-1.10.10-ubuntu-26.04-amd64.qcow2
sha256sum -c "$image.parts.sha256" &&
  cat "$image".part00[1-5] > "$image" &&
  sha256sum -c "$image.sha256"
```

把合并后的 QCOW2 导入支持自定义镜像和 cloud-init 的平台，创建 x86_64 实例并注入 SSH 公钥。默认账号为 `ubuntu`，远端工作目录为 `/home/ubuntu/chipmind-workspace`。在 ChipMind 工作台的运行环境配置中选择 **SSH 服务器**，填写 OpenSSH 别名和远端工作目录，再测试连接。 [镜像说明与验收](docs/releases/v1.10.10-cloud.md)

## 安装与平台

从[应用发布页](https://github.com/EricYXZ/ChipMind-Agent/releases)下载对应平台的在线安装包。首次启动时，应用按自身版本和架构取得清单，验证清单签名及各分卷的 SHA-256，然后配置运行环境。

| 平台 | 首次启动配置 |
| --- | --- |
| Windows 11 x64 | 检查 WSL2，导入 ChipMind 管理的 Linux 环境及 EDA 容器镜像。首次启用 WSL2 时可能需要系统授权和重启。 |
| Ubuntu 26.04 LTS Desktop x64 | 根据系统提示完成依赖安装，再配置应用管理的 rootless Docker 和 EDA 容器镜像。 |

v1.10.10 的桌面清单对应上述两个平台。共享的 EDA 镜像包含 ORFS 实现与仿真环境。ChipMind 的默认工艺为 Nangate45 / FreePDK45，也可选择 SKY130HD 或 GF180MCU-C。使用范围和工艺条件见应用文档及组件许可。 [v1.9.6 组件清单](docs/releases/v1.9.6.md)

## 版本与完整性

- 以已安装的应用版本为准。例如应用 v1.10.10 使用工具链标签 `v1.10.10`，按平台读取 `toolchain-windows-x64.json` 或 `toolchain-linux-x64.json`。
- 在使用分卷前，通过应用验证签名清单。如果需要定位下载问题，可对照清单中同名分卷的字节数和 SHA-256。Windows 使用 `Get-FileHash -Algorithm SHA256`，Linux 使用 `sha256sum`。
- 部分分卷由各平台共享。安装与恢复都由应用根据清单选择所需文件。

## 许可与支持

本仓库自有文档采用 MIT 许可证。发布资产里的工具、Linux 软件包、PDK、规则和其他第三方组件各自沿用其版权和许可条款。组件级来源及对应源码的核对状态见[第三方声明](THIRD_PARTY_NOTICES.md)。

协作者可通过项目协作渠道反馈下载或校验问题，并附应用版本、操作系统、资产名称和脱敏后的错误。安全问题请参阅[安全策略](SECURITY.md)。文档贡献见[贡献说明](CONTRIBUTING.md)。
