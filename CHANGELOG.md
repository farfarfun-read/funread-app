# Changelog

## v1.1.0

- **版本与更新机制**：Release 构建自动对齐 Git Tag 版本号，升级更新检查为 SemVer 语义化版本比较
- **视觉与主题**：默认日间/夜间主题升级为 FunRead 钴蓝紫体系；移除 5 套旧版遗留桌面图标，提供「趣读蓝 / 趣读白」双版本官方自适应图标
- **设置与文案精简**：移除旧版测试版/共存版更新切换与 2.0 迁移入口、清理死代码与未引用多语言资源、重写内置帮助文档
- **安全与性能**：收紧 `ReaderProvider` 默认不对外导出（`exported="false"`）；启动页数据库查询迁至 IO 协程，Debug 构建开启 `StrictMode` 磁盘/主线程监控
- **Android 15/16 适配**：启用预测性返回手势（`enableOnBackInvokedCallback`），优化系统栏对比度与全屏适配
- **工程与 CI**：升级 GitHub Actions 至最新 Node 24 原生版本，提交 `modules/web/pnpm-lock.yaml` 并启用 pnpm 缓存与发版前单元测试门禁

## v1.0.0

- 将应用包名、命名空间、数据库与目录命名统一迁移至 `com.farfarfun.funread` / FunRead（趣读）
- 集成 `farfarfun` 官方品牌图标与文案，移除 Firebase / Google Services 依赖
- 统一 URL Scheme 为 `funread://`，配置固定签名密钥与 Release 自动打包工作流
