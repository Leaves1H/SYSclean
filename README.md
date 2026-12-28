# SYSClean

适用于 Windows 10 / 11 x64 的本地磁盘工具。桌面端使用 Rust、Tauri 2、React 和 TypeScript。运行需要 Microsoft Edge WebView2。

[官网](https://sysclean.loiol.top/) · [已发布版本](https://github.com/Leaves1H/SYSclean/releases/latest)

本分支为 2.0 重写版。已发布的安装包可能仍是上一版。新应用独立安装，不导入旧版数据。

## 使用

- **存储概览** 显示本机可用固定磁盘。悬停查看占用率，进入扫描或空间分析。
- **系统盘清理** 扫描用户和 Windows 临时文件、缩略图、Edge 和 Chrome 默认配置缓存、更新下载缓存及回收站。普通缓存保留最近两天，缩略图和更新下载保留最近七天。按 F5 重新扫描。
- **其他磁盘** 仅查看当前盘回收站和根目录 Temp、Tmp 中超过七天的文件。默认不勾选。
- **软件管理** 汇总注册表和当前用户应用包，容量取安装程序的估算值。通过 Windows 设置完成卸载，回到软件页刷新后可检查用户应用数据中的同名目录。残留检查只提供打开目录的入口。
- **空间分析** 按逻辑大小绘制空间地图。双击进入目录，切换到列表查看全部项目或最大的 30 个文件。硬链接可能重复计数，跳过链接和无权读取的位置。
- **清理记录** 本机应用数据目录下的 history.json 保留最近 200 次操作。释放量按处理成功的文件逻辑大小估算。

**清理不可撤销。** 确认前请核对范围、规则和文件样本（最多 30 条）。回收站操作针对整盘当前用户的内容，包含确认前新放入的文件。请勿在清理期间修改目录。建议普通用户身份运行，无法完整读取的清理目录会被锁定。系统卷信息和 WinSxS 始终禁用。

## 开发与验证

Windows x64 环境需要 Node.js 22、Rust stable MSVC、Visual Studio C++ 桌面开发工具、Windows SDK 和 Chrome。

```sh
npm ci
npm run tauri -- dev
```

```sh
npm run build
npm test
cargo test --locked --manifest-path src-tauri/Cargo.toml
npm run tauri -- build --bundles nsis -- --locked
```

Playwright 在浏览器中注入独立测试数据，输出六页截图。Rust 文件测试只在测试创建的临时路径中写入和删除。PR 构建生成测试安装包。正式发布需在 main 手动运行 Windows desktop 并勾选 publish，版本号应与 Tauri 和 Cargo 配置一致。

## 设计资源

按 1200 × 780 基准设计，随窗口等比缩放。原始图标位于 images/sysclean_desktop_icon_v2.png，打包使用裁去展示留白的多分辨率 ICO。字体从本地依赖打包，应用运行时无需访问字体服务。
