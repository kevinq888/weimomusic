# 未末音乐（weimomusic）

未末音乐是一个 Node.js 在线音乐应用，提供歌曲搜索、榜单、歌手与歌单浏览、收藏和播放清单。网页端的收藏及播放清单保存在当前浏览器。

## 桌面版下载

桌面版提供 Windows 和 macOS 安装包。下载后按系统提示完成安装；桌面版支持系统托盘和黑胶悬浮球。手机和平板请直接访问[在线版](https://weimomusic.onrender.com/)，或按下方说明添加到主屏幕。

### v1.2.65（当前版本）

- 音源不可用或加载失败时先弹出轻提示，约 1 秒后自动切到下一首，不再等用户手动点。
- 连续多首失败会自动停止（最多连跳 3 首），提示“连续多首音源不可用”，避免无限跳歌；用户重新点播会解除冷却。
- 封面与歌手图新增独立缓存：7 天有效期、最多 500 张、跨版本保留，离线也能显示，策略与歌曲缓存一致。
- 手机、桌面 App、网页端共用同一套播放与缓存逻辑。

| 系统 | 下载 |
| --- | --- |
| Android（arm64-v8a） | [weimomusic-1.2.65-android-arm64-v8a.apk](https://github.com/kevinq888/weimomusic/releases/download/v1.2.65/weimomusic-1.2.65-android-arm64-v8a.apk) |
| iPhone / iPad（PWA） | [weimomusic-1.2.65-iphone.zip](https://github.com/kevinq888/weimomusic/releases/download/v1.2.65/weimomusic-1.2.65-iphone.zip) |
| macOS（Apple 芯片） | [weimomusic-1.2.65-mac-arm64.dmg](https://github.com/kevinq888/weimomusic/releases/download/v1.2.65/weimomusic-1.2.65-mac-arm64.dmg) |
| macOS（Intel） | [weimomusic-1.2.65-mac-x64.dmg](https://github.com/kevinq888/weimomusic/releases/download/v1.2.65/weimomusic-1.2.65-mac-x64.dmg) |
| Windows（64 位） | [weimomusic-1.2.65-windows-x64.exe](https://github.com/kevinq888/weimomusic/releases/download/v1.2.65/weimomusic-1.2.65-windows-x64.exe) |

### v1.2.64

- 手机顶栏高度 54 → 70px，歌词严格垂直居中，下方留白更舒展，不再贴着第一张卡片。
- 「我的」头像卡从墨绿色实色块改为与「今日好音乐」一致的浅色卡片：主题色渐变、细边框、柔和投影，8 套主题全部自动适配。
- 手机端继续减负：没有新增模糊层，卡片列表与折叠动画只用 `transform/opacity`，滚动保持轻量。


### v1.2.63

- 修复更新后卡在启动页：像素级空白检测改为「显示过一次页面后」才启用，冷启动首帧不再因 PixelCopy 误报而反复重建 WebView。
- 启动页更快退出：视觉提交只重试一次（500ms），拿不到回执也会直接揭开；新增 15 秒启动兜底日志页，绝不无限停在启动页。
- 首页歌词与卡片之间恢复 18px 呼吸空间，歌词不再贴着内容。
- 「我的」页三个卡片整栏标题都可点击展开/收起；设置卡片补上齿轮图标，样式与收藏、播放清单完全一致。
- 修复没有新版本时仍显示红点：`hidden` 状态现在会真正隐藏底部「我的」、设置卡片和桌面导航上的红点。

### v1.2.62

- 首页与列表页顶部空白收紧、底部底栏预留高度校准，滚动到底不再出现大块空白，所有页面整体上移。
- 「我的」页三个模块（收藏、播放清单、设置与更新）默认收起，右上角按钮展开/收起，首屏更轻、更快。
- 更新改为被动提示：发现新版本只在底部「我的」和设置卡片显示红点与文字，不再自动下载或安装；用户点「检查更新」后才手动更新。
- 切歌背景改为 8 套高区分度深色渐变，每次固定跨越 3 个色系，颜色差异明显且白字对比度保持一致。
- 桌面端导航「我的音乐」也会同步显示更新红点。

### v1.2.61

- 手机 App 顶栏精简：移除左侧菜单/Logo 与右侧更新/主题按钮，只保留中间的滚动歌词；主题切换和检查更新统一收进「我的 → 设置与更新」。
- 「我的」新增设置卡片：主题皮肤、当前版本、检查更新，整行均可点，触控热区 ≥ 58px。
- 桌面播放条长标题修复：歌手与歌名各自固定槽位，超长时在槽内缓慢来回滚动，不再挤占中间歌词和右侧控件。
- 白屏从架构层修复：揭开遮罩前必须拿到 WebView 的“视觉提交”回执，不再只凭 DOM 判断页面正常。
- 新增像素级白屏检测：回前台/冷启动揭开后直接采样屏幕像素，整屏颜色几乎一致（纯白/纯色）会自动重新盖上并强制重绘，两次仍空白则重建 WebView。
- 回前台恢复不再直接刷新页面：先探测/拉起本地 Node 服务，确认端口可用后再加载，避免跳到 Chromium 的白色错误页；App 内也取消了页面自身的整页 reload，避免打断播放。
- 锁屏/切后台回来会显式唤醒 WebView、恢复定时器并强制重新合成一帧，修复“页面活着但屏幕是白的”。


## 本地运行

需要 Node.js 22 或更新版本。

```sh
npm start
```

打开 <http://localhost:3000>。可设置环境变量 `PORT` 更换端口。

## 安装到手机桌面

本站也是可安装的网页 App（PWA），安装后会在手机主屏幕显示“未末音乐”。安卓 Chrome 可点击站点顶栏的“安装”并确认系统提示；iPhone 请在 Safari 使用“分享”→“添加到主屏幕”。微信等内置浏览器通常不提供系统安装提示，请先选择“在浏览器打开”，再使用 Chrome 或 Safari 安装。安装需要由手机系统确认。

## 公开部署

完整的部署步骤、Render 配置、缓存说明和排障方法见[部署指南](docs/DEPLOYMENT.md)。在线地址：[weimomusic.onrender.com](https://weimomusic.onrender.com/)。

完整站点需要运行 Node.js 服务。GitHub Pages 只发布静态文件，无法执行实时榜单抓取、搜索和音频代理。若需自行部署，请将仓库连接到支持 Node.js 或 Docker 的托管平台，并使用以下配置：

- 构建命令：`node --check server.js`（仅做语法检查，无 npm 依赖）
- 启动命令：`npm start`
- 监听端口：平台提供的 `PORT` 环境变量，默认 3000
- Docker：仓库根目录的 `Dockerfile`

仓库根目录的 `render.yaml` 配置了 Render Web Service，可通过 Render Blueprint 连接 GitHub 仓库。线上服务从 GitHub `kevinq888/weimomusic` 的 `main` 分支部署；向仓库推送后，按 Render 服务的自动部署设置发布。Codeup 副本的提交不会更新 Render 服务。

免费实例闲置后可能休眠，首次访问需等待服务启动；实例重启或重新部署后，临时文件缓存可能需要重新抓取。若需跨重启保留缓存，可使用带持久化磁盘的服务计划。

站点从上游公开页面生成榜单和搜索结果。首次访问或六小时缓存过期后会重新获取，因此部署环境需要能访问上游站点。缓存写入 `data/cache/`；播放音频也依赖上游 CDN 可用。
