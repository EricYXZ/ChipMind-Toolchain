# KLayout 0.30.12-chipmind.1

This directory contains the build script, downstream patch and retained GPL license and copyright notices for the independent LVS binary in the v1.10.10 toolchain and cloud image. The production patch is `batched-parent-connections.patch`. Its SHA-256 is `eff765a5f47c844fbe1199b92a392752956ab41472a1f60a81bf572a93a3bb5b`. The build script fetches the exact upstream revision and applies the patch before building. [Upstream KLayout source](https://github.com/KLayout/klayout/tree/e71272c3b178105bd2a2f25af54673a7af7ed60d) · [Upstream source archive](https://github.com/KLayout/klayout/archive/e71272c3b178105bd2a2f25af54673a7af7ed60d.tar.gz)

On Ubuntu, install a C++ compiler, Ruby and Python development headers, Qt5 development tools, SVG development headers and Qt Multimedia development headers. Run `bash build.sh /absolute/new/build-directory`. Output is under `bin-release`. The optional `profile` argument applies a separate diagnostic patch. That patch is included for the build script's profiling option and was excluded from the shipped binary.

此目录提供 v1.10.10 工具链及云镜像独立 LVS 组件的构建脚本、下游补丁及 GPL 许可与版权文件。正式构建使用上面指定的上游提交和 `batched-parent-connections.patch`。常规构建不传 `profile` 参数。
