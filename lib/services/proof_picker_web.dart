// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:math' as math;

/// Membuka pemilih gambar/kamera pada browser, memperkecil resolusi maksimal 720px,
/// dan mengembalikan string base64 JPEG agar ringan disimpan di local storage.
Future<String?> pickProofImageBase64({bool preferCamera = false}) async {
  final completer = Completer<String?>();
  final input = html.FileUploadInputElement()..accept = 'image/*';
  if (preferCamera) {
    input.setAttribute('capture', 'environment');
  }

  StreamSubscription<html.Event>? changeSub;
  changeSub = input.onChange.listen((_) async {
    await changeSub?.cancel();
    final files = input.files;
    if (files == null || files.isEmpty) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }

    final file = files.first;
    final reader = html.FileReader();
    reader.onError.listen((_) {
      if (!completer.isCompleted) completer.complete(null);
    });
    reader.onLoadEnd.listen((_) async {
      try {
        final dataUrl = reader.result?.toString();
        if (dataUrl == null || dataUrl.isEmpty) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }
        final resized = await _resizeDataUrl(dataUrl);
        final commaIdx = resized.indexOf(',');
        final base64Str =
            commaIdx >= 0 ? resized.substring(commaIdx + 1) : resized;
        if (!completer.isCompleted) completer.complete(base64Str);
      } catch (_) {
        if (!completer.isCompleted) completer.complete(null);
      }
    });
    reader.readAsDataUrl(file);
  });

  input.click();
  return completer.future;
}

Future<String> _resizeDataUrl(String dataUrl) async {
  final img = html.ImageElement();
  final loaded = Completer<void>();
  img.onLoad.listen((_) {
    if (!loaded.isCompleted) loaded.complete();
  });
  img.onError.listen((_) {
    if (!loaded.isCompleted) loaded.completeError('Gagal memuat gambar');
  });
  img.src = dataUrl;
  await loaded.future;

  const maxSide = 720.0;
  final rawW = img.naturalWidth.toDouble();
  final rawH = img.naturalHeight.toDouble();
  final srcW = rawW <= 0 ? maxSide : rawW;
  final srcH = rawH <= 0 ? maxSide : rawH;
  final scale = math.min(1.0, maxSide / math.max(srcW, srcH));
  final targetW = math.max(1, (srcW * scale).round());
  final targetH = math.max(1, (srcH * scale).round());

  final canvas = html.CanvasElement(width: targetW, height: targetH);
  final ctx = canvas.context2D;
  ctx.drawImageScaled(img, 0, 0, targetW, targetH);
  return canvas.toDataUrl('image/jpeg', 0.78);
}
