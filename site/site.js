const recording = document.querySelector('#demo-video');
const chapters = [...document.querySelectorAll('[data-video-start]')];
const togglePreview = document.querySelector('#toggle-preview');
const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

// 静音循环沿用实机原画；启用减少动态时等待用户主动播放。
function syncMotionPreference() {
  if (reducedMotion.matches) recording.pause();
  else recording.play().catch(() => {});
}

togglePreview.hidden = false;
togglePreview.addEventListener('click', () => {
  if (recording.paused) recording.play().catch(() => {});
  else recording.pause();
});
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

function syncDialLanguage() {
  if (!dialFrame) return;
  dialFrame.title = translated('可拖动的圆形时间表盘', 'Interactive circular time dial');
  dialFrame.contentWindow.postMessage(`time-dial-vivid:language:${document.documentElement.lang}`, location.origin);
}

// 示例准备好后再同步，覆盖 iframe 加载期间发生的语言切换。
window.addEventListener('message', (event) => {
  if (event.origin === location.origin && event.source === dialFrame?.contentWindow &&
      event.data === 'time-dial-vivid:ready') {
    syncDialLanguage();
  }
});

// 将真实 Flutter 表盘放在原位置，保留页面与上下文。
function openDial(event) {
  if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
  event.preventDefault();
  if (!dialFrame) {
    dialFrame = document.createElement('iframe');
    dialFrame.src = `demo/?embed=1&lang=${document.documentElement.lang}`;
    dialFrame.title = translated('可拖动的圆形时间表盘', 'Interactive circular time dial');
    demoStatus.textContent = translated('正在加载表盘。', 'Loading the dial.');
    dialFrame.addEventListener('load', () => {
      demoStatus.textContent = translated('表盘已打开。', 'The dial is ready.');
      syncDialLanguage();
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
      status.textContent = translated('已复制代码。', 'Code copied.');
    } catch {
      // 本地 HTTP 或权限受限时保留手动复制入口。
      code.parentElement.focus();
      const selection = window.getSelection();
      const range = document.createRange();
      range.selectNodeContents(code);
      selection.removeAllRanges();
      selection.addRange(range);
      status.textContent = translated('已选中代码，可使用系统快捷键复制。', 'Code selected. Use your keyboard shortcut to copy it.');
    }
  });
}

document.addEventListener('vividlanguagechange', () => {
  demoStatus.textContent = '';
  for (const status of document.querySelectorAll('.copy-status')) status.textContent = '';
  syncDialLanguage();
});
