<div align="center">

<sub>WINDOWS DESKTOP UTILITY</sub>

<h1>SYSClean</h1>

<p><strong>先看清空间，再动手清理。</strong></p>
<p>用一个窗口查看磁盘占用、预览清理内容、管理已安装软件。</p>

<p>
  <a href="https://github.com/Leaves1H/SYSclean/releases/latest"><strong>下载 Windows 版 ↓</strong></a>
  &nbsp;·&nbsp;
  <a href="#功能">探索功能</a>
  &nbsp;·&nbsp;
  <a href="#从源码构建">从源码构建</a>
</p>

<p><code>Windows 10 / 11</code> &nbsp; <code>PowerShell 5.1</code> &nbsp; <code>WPF</code></p>

<img src="docs/images/storage-overview.png" width="960" alt="SYSClean 存储概览，展示各磁盘的可用空间、使用率和最近一次清理结果">

<sub>实际界面 · 示例数据</sub>

</div>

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
<p>搜索传统桌面软件和 Windows 应用包，调用官方卸载器或 Windows 包管理器。确认卸载完成后，可以单独检查候选残留目录。</p>
</td>
<td width="50%" valign="top">
<h3>查回每次清理结果</h3>
<p>本机保留清理记录。可按操作、路径或结果筛选最近 200 次操作，查看释放量与失败原因，估算值带有「约」标记。</p>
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

1. 从 [GitHub Releases](https://github.com/Leaves1H/SYSclean/releases/latest) 的 **Assets** 下载 `SYSClean.exe`。
2. 在 Windows 10/11 双击打开。要处理需要管理员权限的系统目录时，右键选择「以管理员身份运行」。
3. 从「概览」选择磁盘开始分析，或进入清理页预览并勾选项目。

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

<details>
<summary>开发与发版流程</summary>

每次更改都从最新的 `main` 创建独立分支。提交并推送分支后，创建 Pull Request 到 `main`，检查通过后在 GitHub 合并。

发布时，从已合并的源码生成并测试 EXE，创建新版本标签，然后把 EXE 上传到 [GitHub Releases](https://github.com/Leaves1H/SYSclean/releases) 的 **Assets**。

</details>
