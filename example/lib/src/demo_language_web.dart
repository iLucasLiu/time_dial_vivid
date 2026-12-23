import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// 仅接受同源父页面发来的语言切换，不重新创建表盘或计时器。
VoidCallback listenDemoLanguage(bool english, ValueChanged<bool> onChange) {
  final window = web.window;
  final parent = window.parent;
  final origin = window.location.origin;
  void setDocumentLanguage(bool english) {
    web.document.documentElement?.setAttribute(
      'lang',
      english ? 'en' : 'zh-CN',
    );
  }

  setDocumentLanguage(english);
  if (parent == null || parent == window) return () {};

  final listener = ((web.MessageEvent event) {
    if (event.source != parent || event.origin != origin) return;
    final data = event.data;
    if (!data.isA<JSString>()) return;
    final message = (data as JSString).toDart;
    final language = switch (message) {
      'time-dial-vivid:language:en' => true,
      'time-dial-vivid:language:zh-CN' => false,
      _ => null,
    };
    if (language == null) return;
    setDocumentLanguage(language);
    onChange(language);
  }).toJS;

  window.addEventListener('message', listener);
  parent.postMessage('time-dial-vivid:ready'.toJS, origin.toJS);
  return () => window.removeEventListener('message', listener);
}
