# 主页维护

主页包含表盘界面截图、在线试用、可复制的 Dart 示例和组件指南。在线试用加载同仓的 Flutter 示例，图片取自实际 Web Release 渲染。

## 本地预览

在仓库根目录执行以下命令，再打开 `http://127.0.0.1:8877`。

```bash
bash tool/build_site.sh
python3 -m http.server 8877 --bind 127.0.0.1 --directory build/site
```

主页源码在此目录，示例源码在 [example](../example)。构建时将静态页、[截图](../doc/screenshots) 和 Flutter 示例合并到 `build/site/`，这个目录可以部署在域名根路径或子路径。构建使用 Bash 和 rsync，预览不需要 Node 或数据库。

## 更新与部署

- 修改界面后，从已构建的独立示例截取预览图。截图采用 460×450 的 Chrome 窗口和嵌入模式，时长使用浅色默认值，时段用深色主题。保留清晰静态图，放进 `doc/screenshots/`。
- 检查桌面和窄屏布局、预览图、示例跳转、代码复制、拖动和计时。示例资源仅在打开示例后加载。
- GitHub Pages 使用 [手动部署工作流](../.github/workflows/pages.yml)。公网分发步骤见 [开发与发布](../doc/publishing.md)。
