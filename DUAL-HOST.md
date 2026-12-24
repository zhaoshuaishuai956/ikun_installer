# 爱坤工具箱双版本构建

本地交付包含 DC2612 与 NX1847 两套 Windows x64 单文件安装器。两者使用同一份业务源码，各自用对应的 UGOPEN 编译。安装器从 NXBIN 下 ugraf.exe 读取主版本号，并检查 UGII/menus。DC2606 和未经验证的更高版本均不自动接受。

| 目标 | 安装器 | 默认部署目录 | HKCU 注册表键 | GitHub 更新标签 |
|---|---|---|---|---|
| DC2612 | release/DC2612/ikun_installer.exe | 系统 Program Files 下的 ikun tools DC2612 | Software\ikun_tools_DC2612 | latest-dc2612 |
| NX1847 | release/NX1847/ikun_installer.exe | D:\Program Files\ikun tools | Software\ikun_tools | latest |

运行目标版本的安装器，核对识别到的根目录后点击安装，首次安装后重启对应宿主。需要同时使用时分别安装。请保持两套工具目录独立。NX1847 会沿用旧配置和已注册的部署目录。DC 版环境变量前缀为 IKUN_DC2612_，NX 版沿用 IKUN_。

DC 专用 Release 尚未发布，手动检查可能提示连接或解析失败。发布前使用本地完整安装包升级。专用标签发布后可设置 IKUN_DC2612_AUTO_CHECK=1 启用首次调用插件时的自动检查。两个标签下的安装器附件均应使用 ikun_installer.exe。原有 GitHub Actions 继续服务 NX1847，DC 版使用下方 Windows 构建脚本，不能把 DC 资源发布到 latest。

## 源码与复现

安装器基于 zhaoshuaishuai956/ikun_installer 的 ef1001d。相邻 plugins 目录保存 8 个私有仓库 master 分支的构建所需源文件与资源，以及双版本适配。请将该目录保留在公开安装器仓库之外。更新插件源码位于安装器的 nxplugin 目录。

需要 PowerShell 7、Visual Studio 2022 x64 C++ 工具、.NET 9 SDK、对应 Siemens SDK。进入 ikun_installer 目录后运行以下命令。

~~~powershell
./build-host.ps1 -Version 2612
./build-host.ps1 -Version 1847
dotnet run --project tests/DeploymentLayoutTests.csproj
python scripts/check-host.py
~~~

非标准路径可用 -Root 指定宿主根目录。测试脚本用 IKUN_SDK_2612 和 IKUN_SDK_1847 覆盖路径。只构建 DC 时仅运行第一条命令。增加更高版本时，先核实 SDK 和 API 变化，再扩展 HostTarget、原生构建参数、更新配置和测试矩阵。

## 验证范围

每个安装包包含 8 个业务插件、更新插件、8 个 DLX、字库、2 份 DWG 配置、活字排版示意图和 13 个启动资源。构建脚本从成品读取资源并校验 SHA-256。测试脚本分别加载 DLL，检查 ufusr 与 ufusr_ask_unload 导出，并解析 DLX。未调用交互式入口。编译器仍提示 ShowByType 和 SetConvergentBodies 的旧重载已弃用。

宿主内验收请使用测试部件，核对中文菜单和图标、实体排样、定位凸台、顶针布局、孔位标注、单线刻字、文字排版、板面导出与活字排版。确认 DWG 文件能重新打开，撤销后模型可恢复，并复核另一版本的菜单和插件目录保持不变。
