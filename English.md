# FunRead

An open-source Android e-book reader by [farfarfun](https://github.com/farfarfun) with custom book sources, local multi-format e-books, RSS feeds, TTS/audiobooks, and a built-in Web UI.

<div align="center">
  <img src="app/src/main/res/drawable/image_funread.png" width="112" alt="FunRead" />
  <p><strong>FunRead · 书香随行</strong></p>
  <p><a href="README.md">中文</a> · <a href="api.md">API</a> · <a href="CHANGELOG.md">Changelog</a></p>
</div>

> FunRead does not provide any built-in content. Users import local books or configure their own sources.

## Features

- **Custom Rule Engine**: Supports CSS (Jsoup), XPath, JSONPath, Regex, and Rhino JavaScript rules for search, discovery, TOC, and content parsing.
- **Local E-Book Formats**: Supports TXT, EPUB, PDF, MOBI/AZW3, and UMD with customizable TXT TOC rules and archive extraction.
- **RSS & Cleanup**: Custom RSS sources and regex/text replacement rules.
- **Customizable Reader**: Custom fonts, themes, backgrounds, spacing, Traditional/Simplified Chinese conversion, and page-turn animations.
- **TTS & Audiobooks**: System TTS, custom HTTP TTS streaming, and Media3 ExoPlayer audiobook playback.
- **Web UI & WebDAV**: Built-in Web bookshelf, source editor, LAN upload, and WebDAV backup/progress sync.

## Project Structure

- `app/`: Main Android application (`com.farfarfun.funread`)
- `modules/book/`: Embedded EPUB / UMD parser library
- `modules/rhino/`: Sandboxed JavaScript engine based on Mozilla Rhino
- `modules/web/`: Built-in Vue 3 + TypeScript + Vite web interface

## API & Deep Links

- Supports both **HTTP / WebSocket API** and **ContentProvider**. See [api.md](api.md).
- One-click import URL scheme:

  ```text
  funread://import/{path}?src={url}
  ```

  Supported `path` values: `bookSource`, `rssSource`, `replaceRule`, `textTocRule`, `httpTTS`, `theme`, `readConfig`, `dictRule`, `addToBookshelf`.

## Building & Releases

Publishing a GitHub Release automatically builds the Web UI and a signed Release APK via [.github/workflows/release.yml](.github/workflows/release.yml), then attaches the APK to the Release.

```bash
# Android Release APK (JDK 17 + Android SDK 36)
./gradlew assembleAppRelease

# Built-in Web UI (Node.js >= 20 + pnpm >= 9)
cd modules/web && pnpm install && SYNC_ASSETS=1 pnpm build
```

## License

Licensed under the GPL-3.0 License. See [LICENSE](LICENSE).
