const recording = document.querySelector('#demo-video');
const chapters = [...document.querySelectorAll('[data-video-start]')];
const togglePreview = document.querySelector('#toggle-preview');
const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

// 静音循环沿用实机原画；启用减少动态时等待用户主动播放。
function syncMotionPreference() {
  if (reducedMotion.matches) recording.pause();
  else recording.play().catch(() => {});
}

function syncPlaybackButton() {
  togglePreview.textContent = recording.paused ? '播放' : '暂停';
  togglePreview.setAttribute('aria-label', recording.paused ? '播放实机演示' : '暂停实机演示');
}

togglePreview.hidden = false;
togglePreview.addEventListener('click', () => {
  if (recording.paused) recording.play().catch(() => {});
  else recording.pause();
});
recording.addEventListener('play', syncPlaybackButton);
recording.addEventListener('pause', syncPlaybackButton);
syncPlaybackButton();
syncMotionPreference();
reducedMotion.addEventListener('change', syncMotionPreference);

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

// 章节高亮随播放位置与循环同步。
recording.addEventListener('timeupdate', () => {
  for (const [index, chapter] of chapters.entries()) {
    const next = chapters[index + 1];
    const active = recording.currentTime >= Number(chapter.dataset.videoStart) &&
      (!next || recording.currentTime < Number(next.dataset.videoStart));
    chapter.setAttribute('aria-pressed', String(active));
  }
});

const tryDemo = document.querySelector('#try-demo');
const stage = document.querySelector('#demo-stage');
const demoStatus = document.querySelector('#demo-status');
tryDemo.hidden = false;
let dialFrame;

// 将真实 Flutter 表盘放在原位置，保留页面与上下文。
function openDial(event) {
  if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
  event.preventDefault();
  if (!dialFrame) {
    dialFrame = document.createElement('iframe');
    dialFrame.title = '可拖动的 Flutter 圆形时间表盘';
    dialFrame.src = 'demo/?embed=1';
    demoStatus.textContent = '正在加载表盘。';
    dialFrame.addEventListener('load', () => {
      demoStatus.textContent = '表盘已打开。';
    }, { once: true });
    stage.replaceChildren(dialFrame);
  }
  dialFrame.scrollIntoView({ block: 'center' });
  dialFrame.focus({ preventScroll: true });
}

for (const button of [tryDemo, ...document.querySelectorAll('[data-open-dial]')]) {
  button.addEventListener('click', openDial);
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
