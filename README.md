# FunRead（趣读）

[farfarfun](https://github.com/farfarfun) 出品的开源 Android 阅读器，支持自定义书源、本地多格式电子书、RSS 订阅、朗读听书与 Web 端协作阅读。

<div align="center">
  <img src="https://farfarfun.com/brand/png/icon/funread-256.png" width="112" alt="FunRead" />
  <p><strong>FunRead · 书香随行</strong></p>
  <p><a href="English.md">English</a> · <a href="api.md">API 文档</a> · <a href="CHANGELOG.md">更新日志</a></p>
</div>

> 本应用本身不提供任何书籍内容，仅作为本地阅读与自定义规则解析工具使用。

## 功能概览

- **自定义书源引擎**：支持 CSS（Jsoup）、XPath、JSONPath、正则与 Rhino JS 规则，覆盖搜索、发现、目录与正文解析。
- **本地多格式阅读**：支持 TXT、EPUB、PDF、MOBI/AZW3、UMD 解析，支持自定义 TXT 目录规则与压缩包导入。
- **RSS 订阅与正文净化**：支持自定义订阅源与替换净化规则。
- **高度可定制阅读体验**：自定义字体、主题配色、背景、行距、段距、简繁转换与多种翻页动画。
- **朗读与听书**：支持系统 TTS、自定义 HTTP TTS 流式朗读与有声书播放。
- **Web 端协同与 WebDAV**：内置局域网 Web 书架、传书与源编辑器，支持 WebDAV 备份与阅读进度同步。

## 工程结构

| 路径 | 说明 |
| --- | --- |
| `app/` | Android 主工程（包名 `com.farfarfun.funread`，Kotlin + ViewBinding + Room + OkHttp/Cronet + Glide + Media3） |
| `modules/book/` | 内嵌 EPUB / UMD 解析模块 |
| `modules/rhino/` | 基于 Mozilla Rhino 的 JS 脚本引擎与安全沙箱 |
| `modules/web/` | Vue 3 + TypeScript + Vite 内嵌 Web 端工程 |

## 接口与一键导入

- 提供 **HTTP / WebSocket API** 与 **ContentProvider** 两种接入方式，详见 [api.md](api.md)。
- URL Scheme 一键导入格式：

  ```text
  funread://import/{path}?src={url}
  ```

  支持的 `path` 类型：`bookSource`、`rssSource`、`replaceRule`、`textTocRule`、`httpTTS`、`theme`、`readConfig`、`dictRule`、`addToBookshelf`。

## 构建与发布

### GitHub Release 自动构建

发布 GitHub Release 时，[.github/workflows/release.yml](.github/workflows/release.yml) 会自动构建 Web 端产物并打入签名 Release APK，随后直接上传至对应 Release 附件。

### 本地构建

Android（需 JDK 17 与 Android SDK `compileSdk 36`）：

```bash
./gradlew assembleAppRelease
```

内嵌 Web 端（需 Node.js >= 20 与 pnpm >= 9）：

```bash
cd modules/web
pnpm install
SYNC_ASSETS=1 pnpm build
```

## 开源协议

基于 GPL-3.0 开源协议发布，详见 [LICENSE](LICENSE)。
