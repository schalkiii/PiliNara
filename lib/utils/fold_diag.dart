import 'dart:io';
import 'dart:ui' show Rect, Size;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

String foldSize(Size? size) => size == null
    ? 'null'
    : '${size.width.toStringAsFixed(1)}x${size.height.toStringAsFixed(1)}';

String foldRect(Rect? rect) => rect == null
    ? 'null'
    : '${rect.width.toStringAsFixed(1)}x${rect.height.toStringAsFixed(1)}';

/// 折叠屏横屏留白诊断版临时日志开关。
/// 正式版发布时置为 false 即可，调用点无需删除。
const bool foldDiagEnabled = true;

Future<File?>? _fileFuture;
Future<void> _tail = Future.value();

Future<File?> _resolveFile() {
  return _fileFuture ??= () async {
    try {
      final dir = await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
      return File('${dir.path}/fold_diag.log');
    } catch (_) {
      return null;
    }
  }();
}

void foldLog(String tag, String message) {
  if (!foldDiagEnabled) return;
  final line = '${DateTime.now().toIso8601String()} [$tag] $message';
  debugPrint('FOLD_DIAG $line');
  _tail = _tail.then((_) async {
    final file = await _resolveFile();
    if (file == null) return;
    try {
      await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
    } catch (_) {}
  });
}
