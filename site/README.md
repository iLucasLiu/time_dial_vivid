# 主页维护

首屏展示 Android 手机上的云刻倒计时实拍。时长编辑和暂停状态的截图来自同一部手机；在线试用运行独立 Flutter 示例。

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
- [封面和状态截图](../doc/screenshots) 由真机截图等比例裁切。互动区的时段封面来自独立 Web 示例。
- 复核桌面和窄屏布局、视频播放与章节定位、互动示例、以及代码复制。对外部署由 [GitHub Pages 手动工作流](../.github/workflows/pages.yml) 完成。
