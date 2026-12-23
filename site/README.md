# 主页维护

[在线主页](https://ilucasliu.github.io/time_dial_vivid/) · [源码仓库](https://github.com/iLucasLiu/time_dial_vivid)

首屏以正视的手机画面静音循环播放 Android 真机录屏。系统开启减少动态效果时先显示封面，可手动播放。在线试用区直接显示 Flutter 表盘，滚动接近试用区时由浏览器加载。

两个语言入口会更新网页与嵌入表盘的标签，保留已设置的时长、起止时段和计时状态。可用 `?lang=en` 或 `?lang=zh-CN` 分享对应语言。

## 本地预览

在仓库根目录执行以下命令，再打开 `http://127.0.0.1:8877`。

```bash
bash tool/build_site.sh
python3 -m http.server 8877 --bind 127.0.0.1 --directory build/site
```

构建将静态页、真机素材和 [Flutter 示例](../example) 合并到 `build/site/`。使用 Bash 和 rsync，可部署到域名根路径或子路径。

## 素材与部署

- 应用截图、录屏和设备框保持正视。按界面原比例等比缩放或裁切，避免旋转、倾斜和透视变形。
- [android-demo.mp4](media/android-demo.mp4) 从两段真机录屏剪辑，展示拖动设时和开始、暂停、重置。裁掉系统状态栏和页面底部，保留真实操作区域。成片为 720×1024、11 秒、无音轨。
- [封面和状态截图](../doc/screenshots) 由真机截图等比例裁切。
- 复核桌面和窄屏布局、静音循环、暂停、章节定位和本页试用。对外部署由 [GitHub Pages 手动工作流](../.github/workflows/pages.yml) 完成。

主页的 MIT 链接读取根目录 [LICENSE](../LICENSE)。GitHub 入口指向 [组件仓库](https://github.com/iLucasLiu/time_dial_vivid)。
