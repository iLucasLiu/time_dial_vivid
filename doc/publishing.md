# 开发与发布

## 本地开发

运行 `bash tool/check.sh`，解析依赖、分析组件与独立示例，并运行各自的测试。加上 `--site` 同时构建展示页和 Web Release 示例。

可以用 `FLUTTER_BIN=/absolute/path/to/flutter bash tool/check.sh --site` 指定 Flutter SDK，也可以指定宿主的固定 Flutter 包装脚本。组件与示例使用同一个 SDK。

## GitHub 与主页

将仓库提交到确认的 GitHub 地址后，`Package checks` 会用官方 Flutter 3.41.0 和 stable 检查代码、示例与 Web 构建。

要部署主页，在仓库 Settings → Pages 的 Source 选择 GitHub Actions，再手动运行 `Component website`。该流程构建静态站点与同一份 Flutter 示例，上传 `build/site/`。以 Actions 返回的站点地址为准。 [GitHub Pages 官方流程](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)

## pub.dev

准备公开分发时，核对 [MIT 许可](../LICENSE)、组件名、版本、仓库地址、主页和分发素材，再执行这些检查。

1. 更新 `pubspec.yaml` 版本和 `CHANGELOG.md`，运行 `bash tool/check.sh --site`。
2. 运行 `dart pub publish --dry-run`，检查包内容。源码、独立示例、测试、文档和静态截图保留，主页与生成物由 [归档规则](../.pubignore) 排除。确认包中没有宿主项目标识、凭据、配置或大型录屏，再按官方预检修正。
3. 提交后复核工作区与预检，通过授权账号手动执行 `dart pub publish`，在 pub.dev 核对版本。
4. 使用同一个发布提交创建 Git 标签和 GitHub Release。开发版使用对应的预发布版本号。

Git 推送、主页部署、pub.dev 上传各有自己的入口，检查工作流只做验证。 [Dart 官方发布指南](https://dart.dev/tools/pub/publishing)

## 更新宿主

正式版本可用后，将宿主中的 `path` 依赖切换到目标版本。引用 GitHub 发布版时使用 `git` 和版本标签，核对锁文件的 `resolved-ref` 与标签提交一致。使用 pub.dev 时核对锁文件为 `hosted`，再运行宿主项目的分析与相关测试。
