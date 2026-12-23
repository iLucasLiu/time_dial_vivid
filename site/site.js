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

const dialFrame = document.querySelector('#dial-demo');

function syncDialLanguage() {
  dialFrame.title = translated('可拖动的圆形时间表盘', 'Interactive circular time dial');
  dialFrame.contentWindow?.postMessage(
    `time-dial-vivid:language:${document.documentElement.lang}`, location.origin,
  );
}

// 示例就绪后再次同步，支持 iframe 懒加载和页面切换语言。
window.addEventListener('message', (event) => {
  if (event.origin === location.origin && event.source === dialFrame.contentWindow &&
      event.data === 'time-dial-vivid:ready') {
    syncDialLanguage();
  }
});
dialFrame.addEventListener('load', syncDialLanguage);
syncDialLanguage();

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
  for (const status of document.querySelectorAll('.copy-status')) status.textContent = '';
  syncDialLanguage();
});
