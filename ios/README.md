# 未末音乐 iOS / TestFlight 壳工程

这是 iPhone 原生壳：用 `WKWebView` 承载线上 PWA（https://weimomusic.onrender.com），
支持全屏、下拉刷新、后台音频、外链跳 Safari、渲染进程被回收后自动重载。

> 苹果不允许“下载即装”的 IPA。要装到 iPhone，必须通过 TestFlight（推荐）或 App Store 签名分发。

## 1. 准备

- macOS + Xcode 15 或更高版本
- Apple Developer Program 账号（个人/公司均可，99 美元/年）
- 已部署最新网页版到 Render（壳加载的是线上地址）

## 2. 改成你自己的 Bundle ID

`com.weimo.music` 可能已被占用。打开 `ios/WeimoMusic.xcodeproj`，在
`WeimoMusic` Target → Signing & Capabilities：

1. Team 选择你的开发者团队
2. Bundle Identifier 改成你自己的，例如 `com.yourname.weimomusic`
3. 勾选 Automatically manage signing

## 3. 在 App Store Connect 建 App

1. 登录 https://appstoreconnect.apple.com
2. 「我的 App」→「+」→ 新建 App
3. Bundle ID 选第 2 步填的那个，名称填「未末音乐」
4. 记下 Apple ID（一串数字），备用

## 4. 一键打包

```bash
export DEVELOPMENT_TEAM=你的10位TeamID
bash ios/build-testflight.sh
```

脚本会自动读取 `package.json` 的版本号和 Android 的 versionCode，
归档并导出 `build/ios/export/WeimoMusic.ipa`。

## 5. 上传 TestFlight

方式 A：Xcode → Window → Organizer → 选中最新 Archive → Distribute App → App Store Connect → Upload

方式 B：使用 App Store Connect API Key（推荐，可重复执行）：

```bash
export ASC_API_KEY=你的KeyID
export ASC_API_ISSUER=你的IssuerID
bash ios/build-testflight.sh
```

上传后在 App Store Connect → TestFlight 添加测试员（内部测试员无需审核；
外部测试员首次需要 Beta App Review）。

## 6. 修改加载地址 / 版本

- 加载地址：`ios/WeimoMusic/WebViewController.swift` 里的 `startURL`
- 版本号：打包脚本自动从 `package.json` 与 `android/AndroidManifest.xml` 读取
- 图标：`ios/WeimoMusic/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`（1024×1024，不能带透明通道）

## 注意

- 纯网页壳在 App Store 正式审核时可能触发 Guideline 4.2（Minimum Functionality），
  TestFlight 内部测试不受此限制；对外分发建议补充原生能力（推送、离线下载、锁屏控制等）。
- 后台音频依赖 `UIBackgroundModes: audio` 与 `AVAudioSession.playback`，已在工程里配置。
- 网页版更新后壳无需重新发版，重新打开 App 即加载最新页面。
