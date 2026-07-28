import 'package:flutter/material.dart';

class ChatWallpaperPainter extends CustomPainter {
  const ChatWallpaperPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 28.0;
    const radius = 1.3;

    for (double y = 0; y < size.height; y += spacing) {
      final filaPar = (y / spacing).round().isEven;
      final offsetX = filaPar ? 0.0 : spacing / 2;
      for (double x = -spacing; x < size.width + spacing; x += spacing) {
        canvas.drawCircle(Offset(x + offsetX, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ChatWallpaperPainter oldDelegate) =>
      oldDelegate.color != color;
}
