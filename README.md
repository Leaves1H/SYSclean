<div align="center">

<sub>WINDOWS DESKTOP UTILITY · VERSION 1.0</sub>

<h1>SYSClean</h1>

<p><strong>先看清空间，再动手清理。</strong></p>
<p>用一个窗口看清磁盘占用、预览清理内容，管理已安装的软件。</p>

<p>
  <a href="https://github.com/Leaves1H/SYSclean/releases/latest"><strong>下载 Windows 版 ↓</strong></a>
  &nbsp;·&nbsp;
  <a href="#界面一览">界面一览</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/Leaves1H/SYSclean/releases/tag/v1.0.0">v1.0.0 Release Notes</a>
</p>

<p><code>Windows 10 / 11</code> &nbsp; <code>安装向导</code> &nbsp; <code>本机扫描</code></p>

<img src="docs/images/storage-overview.png" width="960" alt="SYSClean 存储概览，展示各磁盘的可用空间、使用率和最近一次清理结果">

<sub>SYSClean 1.0 存储概览 · 实际界面，示例数据</sub>

</div>

## 界面一览

v1.0.0 按 Figma 设计稿重构了 Windows 桌面界面。左侧导航连接存储概览、系统盘清理、其他磁盘、软件管理、空间分析和清理记录。选中清理项目或软件后，可直接在右侧查看详情。

<table>
<tr>
<td width="50%" valign="top">
<a href="docs/images/system-cleanup.png"><img src="docs/images/system-cleanup.png" alt="系统盘清理界面，展示可释放容量、清理等级与所选项目详情"></a>
<h3>系统盘清理</h3>
<p>查看项目路径、风险和预计释放量，确认一次后开始清理。完成页会汇总释放量和跳过或失败的项目数。</p>
</td>
<td width="50%" valign="top">
<a href="docs/images/space-analysis.png"><img src="docs/images/space-analysis.png" alt="空间分析界面，展示可下钻的磁盘空间地图和所选目录详情"></a>
<h3>空间分析</h3>
<p>在空间地图、目录概览和大文件之间切换。分析期间可以继续浏览其他页面，进度和取消入口随时可用。</p>
</td>
</tr>
</table>

## 功能

<table>
<tr>
<td width="50%" valign="top">
<h3>看清空间用在哪</h3>
<p>从概览进入任意固定磁盘，按大小查看目录，或切换到空间地图。色块面积表示占用大小，点击目录可进入下一级。大文件视图列出所选目录及其子目录中最大的 30 个文件。</p>
</td>
<td width="50%" valign="top">
<h3>清理前先看一眼</h3>
<p>系统盘和其他盘分别扫描。点选一项即可查看匹配规则和最多 30 个文件样本，也可以一键仅选安全项。</p>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<h3>卸载后检查残留</h3>
<p>按软件名称或发布者搜索，查看版本、容量和安装位置。卸载完成后列表自动刷新，可打开候选残留目录逐项确认。</p>
</td>
<td width="50%" valign="top">
<h3>查回每次清理结果</h3>
<p>查看累计释放量、操作次数和最近一次清理。可按操作类型、处理结果或关键词筛选最多 200 条本机记录，选中记录即可查看处理明细和失败原因。</p>
</td>
</tr>
</table>

## 清理等级

| 等级 | 默认选择 | 处理方式 |
| --- | --- | --- |
| 🟢 **安全清理** | 勾选 | 包含符合规则的临时文件和可重建缓存。可手动取消。 |
| 🟠 **谨慎清理** | 不勾选 | 回收站、其他盘的 `Temp` / `Tmp`、可处理的更新缓存和软件残留。风险会显示在同一张确认弹窗里。 |
| 🔴 **不可清理** | 锁定 | 用于受保护目录、权限不足或无法安全遍历的项目。 |

> 空间分析按文件逻辑大小统计，跳过符号链接或其他重解析点，以及无权限位置。卸载残留扫描以安装位置和软件名称匹配为线索，候选目录由用户逐项确认。

## 快速上手

1. 从 [GitHub Releases](https://github.com/Leaves1H/SYSclean/releases/latest) 的 **Assets** 下载 `SYSClean-Setup.exe`。
2. 在 Windows 10/11 双击安装包，按中文向导操作。默认位置是 `%LOCALAPPDATA%\Programs\SYSClean`，也可以在向导中选择目录。
3. 安装会创建「SYSClean」桌面快捷方式和开始菜单入口。打开后，从「存储概览」选择磁盘，或进入清理页预览要处理的项目。

安装仅针对当前 Windows 用户。要处理需要管理员权限的系统目录时，可右键快捷方式选择「以管理员身份运行」。

**升级**：运行新版安装包，继续使用原安装目录。若提示程序正在运行，先关闭 SYSClean 再重试。

**卸载**：打开 Windows 设置 → 应用，在应用列表中找到 SYSClean，选择「卸载」。安装文件、桌面和开始菜单快捷方式会被移除，清理记录仍保存在 `%LOCALAPPDATA%\SYSClean\History`。

**校验下载**：发布附件 `SHA256SUMS.txt` 中有安装包的 SHA-256 值。可以用 `Get-FileHash .\SYSClean-Setup.exe` 查看本地文件的哈希。

**版本与更新**：窗口右上角显示当前版本。安装版启动后会在后台向 GitHub 查询最新正式版。也可以点击版本号立即检查。发现更新时，点击旁边的提示即可打开发布页并获取新版安装包。

**键盘操作** &nbsp; `Ctrl+F` 聚焦当前页搜索框 · `F5` 刷新当前页 · `Esc` 取消空间分析。

<details>
<summary>看清清理与卸载的范围</summary>

系统盘会识别回收站、用户临时文件、Windows 临时文件、缩略图和浏览器缓存，以及可处理的 Windows 更新下载缓存。其他盘扫描回收站和磁盘根目录下的 `Temp` / `Tmp`。

卸载由登记的卸载程序或 Windows 包管理器执行，之后再查看候选残留。共享运行库、驱动、服务、计划任务和注册表由原卸载流程或 Windows 管理。卸载完成后软件列表会自动刷新，删除残留后界面会更新剩余目录。

空间分析在后台运行，切到其他页面也会继续。窗口底部会显示进度并保留取消入口。短时间内可复用最近的分析结果，清理结束后缓存会失效。界面动效遵循 Windows 的动画设置。

</details>

## 从源码构建

先关闭正在运行的 SYSClean，然后在仓库目录打开 Windows PowerShell：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-SYSClean.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Smoke.Tests.ps1
```

构建产物是仓库根目录的 `SYSClean.exe`。冒烟测试使用独立的临时样例，验证界面与核心流程。入口界面在 [SYSClean.ps1](SYSClean.ps1)，清理和分析逻辑在 [SYSClean.Core.psm1](src/SYSClean.Core.psm1)。

要在本机制作安装包，执行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-SYSCleanInstaller.ps1 -Version 1.0.0
```

产物位于 `dist\SYSClean-Setup.exe`。脚本会下载并校验 NSIS 编译器，也支持用 `-MakensisPath` 指定现有的编译器。上述命令只在本机生成文件。

<details>
<summary>分支、测试与自动发版</summary>

每次更改都从最新的 `main` 创建独立分支。提交并推送分支后，创建 Pull Request 到 `main`，检查通过后在 GitHub 合并。

Pull Request 会运行源码和安装测试，用于合并前验证。

安装、源码、测试或发布流程相关改动合并到 `main` 后，[发布工作流](.github/workflows/release.yml) 会自动执行以下步骤：

1. 在 GitHub Actions 的 Windows 环境测试源码并构建安装包。
2. 实测安装、重复安装、桌面和开始菜单快捷方式、启动及卸载。
3. 将安装包和 SHA-256 校验文件上传到 Release 草稿，核对上传后的哈希，随后发布。发布说明会写明安装方式、此次变更和对应源码提交。

版本默认自动增加修订号，例如 `v1.0.0` → `v1.0.1`。发大版本时，在发版分支修改 [最低发布版本](.github/release/minimum-version.txt)，并可在 `.github/release/` 加入对应版本的英文更新说明，例如 [v1.0.0.md](.github/release/v1.0.0.md)。纯 README 等文档修改不会触发发版。失败时可在 [Actions](https://github.com/Leaves1H/SYSclean/actions) 查看日志并重跑失败流程。安装包和 EXE 都作为构建产物处理。

</details>
