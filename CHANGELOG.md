# 变更日志

## 2.2.0 — 统一安装器

- 一份安装器可选择 DC2612 或 NX1847，两个版本可以共存。
- 8 个插件及更新入口分别编译，按宿主检查和下载增量资源。
- 修复 Siemens 只读菜单配置导致的安装失败，注册后恢复只读属性。

## 2026-09-22 — 仓库与发布链迁移至 GitHub

- **变更**: 项目从自托管 Gitea 迁移到 GitHub (`zhaoshuaishuai956` 账号下的
  `ikun_installer` 公开仓库)，CI 打包流水线由 Gitea Actions 迁移为 GitHub Actions。
- **变更**: 安装器「检查更新」端点由已停用的 `gt.h.zss.fan:2233` 改为
  `https://api.github.com/repos/zhaoshuaishuai956/ikun_installer/releases/tags/latest`。
- **变更**: 配置项 `gitea_api` 更名 `release_api`（注册表 `HKCU\Software\ikun_tools`），
  属性 `GiteaLatestApi` 更名 `LatestReleaseApi`。
- **变更**: 打包流水线 runner 由自建 act_runner 标签 `dotnet` 改为 GitHub 托管
  `ubuntu-latest` + `actions/setup-dotnet@9.0.x`；新增 `actions/checkout`。
- **移除**: `.gitea/workflows/`（GitHub 不识别该目录）。
- **注意**: GitHub 单文件硬上限 100 MB，历史中的 `publish/ikun_installer.exe`(100.9 MB)
  已在迁移时从 git 历史移除。

## Unreleased

- **优化**: 8 个在册业务插件正式换用紫色品牌功能图标，保持原菜单按钮与功能注册不变。
- **变更**: 紫色技术图标设计方法经确认写入权威规范，设计源、32 px 接触表与生产 BMP 保持同源。
- **新增**: 为全部在册业务插件建立“对象—动作—结果—区别特征”图标语义表，并加入与 `plugins.json` 的防漂移检查。
- **修复**: 本地远程组装与 CI 拉仓改用无凭证 URL 和临时 `GIT_ASKPASS`，并让本地组装失败时完整保留旧部署目录。
- **新增**: 接入 type_layout（活字排版）插件，纳入注册清单、NX 菜单/Ribbon 和自动打包流程。
- **优化**: 固化 NX 菜单/Ribbon 图标规范；新图标采用 32×32、24 位 BMP，既有 24×24 图标在迁移期保持可用并由一致性检查报警。
- **优化**: 七个在册业务插件图标已重绘并升级为 32×32、24 位 BMP，消除 Ribbon LARGE_IMAGE 对 24×24 位图的放大模糊。
- **测试**: 安装器基线版本提升至 v2.1.1，用于验证增量资源更新与完整安装器更新链路。

- **变更**: 将 NX 技术知识、开发规范、AI 提示词和历史红队证据归并到安装器仓，确立唯一权威规范
- **新增**: 每个 NX 会话首次点击任意业务插件时强提醒检查更新，同一会话不重复弹出
- **变更**: 已有插件改为原目录原子热覆盖，bar 上已有功能无需重启；仅新增插件需重启 NX
- **变更**: 所有子项目中文名统一为四字功能名，并新增严格一致性校验
- **修复**: NX 界面点击「检查更新」时延迟自动检查与重复请求反复弹出更新对话框
- **新增**: 安装器自动更新系统（Gitea 版本对比 / 代理配置 / 下载 / NX 内「检查更新」按钮）
- **变更**: 插件显示名去掉「爱坤-」前缀，统一为功能简名（如「顶针布局」）
- **新增**: 接入 text_auto_layout（文字拉伸排版）与 plate_dwg_export（板面轮廓导出 DWG）插件
- **新增**: 功能区 Ribbon 选项卡直显（仿燕秀，v2.1.0 里程碑）
- **新增**: 接入 single_line_text 单线字体刻字插件（v2.0.1 里程碑）

## v2.1.0 (2026-07-08)

- **新增**: 爱坤工具箱以 Ribbon 选项卡直显于 NX 功能区
- **修复**: 恢复被误转为 LFS 指针的图标二进制（修复重建报 CS7065）

## v2.0.1 (2026-07-07)

- **新增**: 接入 single_line_text 单线字体刻字插件并重新打包
