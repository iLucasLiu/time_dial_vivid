const recording = document.querySelector('#demo-video');
const chapters = [...document.querySelectorAll('[data-video-start]')];
if (recording) {
  document.querySelector('#watch').addEventListener('click', () => {
    recording.play().catch(() => {});
  });
  for (const chapter of chapters) {
    chapter.hidden = false;
    chapter.addEventListener('click', () => {
      recording.currentTime = Number(chapter.dataset.videoStart);
      recording.play().catch(() => {});
    });
  }
  // 播放与拖动进度条时同步章节高亮。
  recording.addEventListener('timeupdate', () => {
    for (const [index, chapter] of chapters.entries()) {
      const next = chapters[index + 1];
      const active = recording.currentTime >= Number(chapter.dataset.videoStart) &&
        (!next || recording.currentTime < Number(next.dataset.videoStart));
      chapter.setAttribute('aria-pressed', String(active));
    }
  });
}

const tryDemo = document.querySelector('#try-demo');
if (tryDemo) {
  const stage = document.querySelector('#demo-stage');
  const status = document.querySelector('#demo-status');
  let frame;

  function revealDemo() {
    frame.scrollIntoView({ block: 'center' });
    frame.focus({ preventScroll: true });
  }

  // 保留链接作为无脚本和新标签打开的入口，普通点击才在本页加载。
  function openDemo(event) {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    if (frame) {
      revealDemo();
      return;
    }

    frame = document.createElement('iframe');
    frame.title = '可拖动的 Flutter 圆形时间表盘';
    frame.src = tryDemo.href;
    status.textContent = '正在加载表盘演示。';
    frame.addEventListener('load', () => {
      status.textContent = '表盘演示已打开。';
    }, { once: true });
    stage.replaceChildren(frame);
    revealDemo();
  }

  tryDemo.addEventListener('click', openDemo);
}

for (const button of document.querySelectorAll('[data-copy]')) {
  const code = document.getElementById(button.dataset.copy);
  const status = document.getElementById(`${code.id}-status`);
  button.hidden = false;
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(code.textContent);
      status.textContent = '已复制代码。';
    } catch {
      // 本地 HTTP 或权限受限时保留手动复制入口。
      code.parentElement.focus();
      const selection = window.getSelection();
      const range = document.createRange();
      range.selectNodeContents(code);
      selection.removeAllRanges();
      selection.addRange(range);
      status.textContent = '已选中代码，可使用系统快捷键复制。';
    }
  });
}
