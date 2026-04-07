import 'dart:io';
// ignore: unused_import
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
// ignore: unnecessary_import
import 'package:flutter/services.dart';

void main() {
  // Create a simple colored square with a brain symbol
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  
  // Draw background
  const rect = Rect.fromLTWH(0, 0, 108, 108);
  final paint = Paint()..color = const Color(0xFF009688);
  canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(24)), paint);
  
  // Draw brain shape
  final brainPaint = Paint()..color = const Color(0xFF4DB6AC);
  final brainPath = Path();
  brainPath.moveTo(36, 36);
  brainPath.quadraticBezierTo(48, 24, 72, 36);
  brainPath.quadraticBezierTo(84, 48, 72, 72);
  brainPath.quadraticBezierTo(48, 84, 36, 72);
  brainPath.quadraticBezierTo(24, 48, 36, 36);
  brainPath.close();
  canvas.drawPath(brainPath, brainPaint);
  
  // Draw eyes
  final eyePaint = Paint()..color = Colors.white;
  canvas.drawCircle(const Offset(42, 42), 4, eyePaint);
  canvas.drawCircle(const Offset(66, 42), 4, eyePaint);
  
  // Draw smile
  final smilePath = Path();
  smilePath.moveTo(44, 70);
  smilePath.quadraticBezierTo(54, 76, 64, 70);
  final smilePaint = Paint()
    ..color = Colors.white
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke;
  canvas.drawPath(smilePath, smilePaint);
  
  final picture = recorder.endRecording();
  final image = picture.toImageSync(108, 108);
  
  // Save to file
  saveImage(image, 'assets/icons/launcher_icon.png');
}

Future<void> saveImage(ui.Image image, String path) async {
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final pngBytes = byteData!.buffer.asUint8List();
  
  final file = File(path);
  await file.create(recursive: true);
  await file.writeAsBytes(pngBytes);
  
  print('Saved launcher icon to $path');
}