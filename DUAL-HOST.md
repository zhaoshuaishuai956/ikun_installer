# 统一安装器与独立更新通道

运行同一个 ikun_installer.exe，选择 DC 2612 或 NX 1847。需要共存时，分别运行一次。首次安装后重启所选宿主。已安装旧版 DC 测试包的用户请先手动运行一次新版安装器。

| 宿主 | 资源标签 | 默认目录 | HKCU 配置 |
|---|---|---|---|
| DC2612 | latest-dc2612 | 系统 Program Files 下的 ikun tools DC2612 | Software\ikun_tools_DC2612 |
| NX1847 | latest | D:\Program Files\ikun tools | Software\ikun_tools |

每次打开宿主后，首次使用插件会按当前宿主检查更新。命令行参数 --host 2612 或 --host 1847 指定目标。设置 IKUN_DC2612_AUTO_CHECK=0 可关闭 DC 首次调用检查。两套 DLL 分别编译，更新前核对 GitHub 标签、清单中的 host_version 和文件哈希。两个版本不要配置到同一目录。

## 本地构建

在 Windows 安装 VS 2022 C++ x64 工具、PowerShell 7、.NET 9 SDK 和两个 Siemens UGOPEN SDK。将 plugins.json 的八个私有仓库分别检出到与安装器仓库并列的 plugins 目录下，保留各仓库名。在安装器根目录执行以下命令。

~~~powershell
./build-host.ps1
python ci/check-hosts.py
python scripts/check-host.py
dotnet run --project tests
~~~

非标准 SDK 路径用 -DcRoot 和 -NxRoot 指定。成品在相邻 release 目录。更新插件时将 NX1847 DLL 放在子仓库根目录，DC2612 DLL 放在子仓库 dc2612 目录，重新生成 native.sha256 核对编译输入及两份制品。更新入口 DLL 同样分置于 nxplugin 和 nxplugin/dc2612。协调发布时，子仓库提交消息中使用 [unified-release]，由安装器合并统一触发一次打包。平时单独更新插件仍触发打包。

GitHub Actions 从各私有仓库收集资源，校验两组文件并只编译一次 EXE。分别为两个通道生成清单，上传并校验附件后切换发布标签。已有 NX1847 用户沿用 latest。
