import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'proof_picker_stub.dart'
    if (dart.library.html) 'proof_picker_web.dart' as platform_picker;

/// Membuka kamera perangkat (mobile browser) atau pemilih file gambar (web)
/// dan mengembalikan gambar terkompresi dalam format base64.
Future<String?> pickProofImageBase64({bool preferCamera = false}) {
  return platform_picker.pickProofImageBase64(preferCamera: preferCamera);
}

/// Menghasilkan gambar PNG bukti pengerjaan berstempel waktu (untuk demo/desktop).
Future<String> generateDemoProofBase64({
  required String taskTitle,
  required String memberName,
}) async {
  const width = 640.0;
  const height = 400.0;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

  // Latar krem kertas notebook
  final bgPaint = Paint()..color = const Color(0xFFF7F1E8);
  canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), bgPaint);

  // Header coklat rajut
  final headerPaint = Paint()..color = const Color(0xFF563B2C);
  canvas.drawRect(const Rect.fromLTWH(0, 0, width, 84), headerPaint);

  // Bingkai jahitan dalam
  final borderPaint = Paint()
    ..color = const Color(0xFFA67B5B)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(16, 16, width - 32, height - 32),
      const Radius.circular(18),
    ),
    borderPaint,
  );

  void drawText(
    String text,
    Offset offset, {
    double fontSize = 18,
    FontWeight weight = FontWeight.normal,
    Color color = const Color(0xFF2C1E16),
    double maxWidth = width - 72,
  }) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textDirection: TextDirection.ltr,
        maxLines: 3,
        ellipsis: '...',
      ),
    )
      ..pushStyle(
        ui.TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
        ),
      )
      ..addText(text);
    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: maxWidth));
    canvas.drawParagraph(paragraph, offset);
  }

  drawText(
    'BUKTI PENGERJAAN TUGAS',
    const Offset(36, 30),
    fontSize: 22,
    weight: FontWeight.bold,
    color: Colors.white,
  );

  drawText(
    'Tugas: $taskTitle',
    const Offset(36, 114),
    fontSize: 22,
    weight: FontWeight.bold,
    color: const Color(0xFF2C1E16),
  );

  drawText(
    'Penanggung Jawab: $memberName',
    const Offset(36, 200),
    fontSize: 17,
    weight: FontWeight.w600,
    color: const Color(0xFF563B2C),
  );

  final now = DateTime.now();
  final stamp =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
      '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

  drawText(
    'Terverifikasi Kamera · $stamp',
    const Offset(36, 318),
    fontSize: 15,
    weight: FontWeight.w600,
    color: const Color(0xFF3A7D44),
  );

  final picture = recorder.endRecording();
  final image = await picture.toImage(width.toInt(), height.toInt());
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final bytes = byteData!.buffer.asUint8List();
  return base64Encode(bytes);
}
