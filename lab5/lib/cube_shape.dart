import 'package:flutter/material.dart';

import 'shape.dart';
import 'drawing_mixins.dart';

class CubeShape extends Shape with LineDrawing, RectangleDrawing {
  const CubeShape(super.start, super.end);

  @override
  void draw(Canvas canvas) {
    final front = Rect.fromPoints(start, end);

    final paint = Paint()
      ..color = Colors.teal.shade700
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final shift = Offset(front.width * 0.25, -front.height * 0.25);

    final back = front.shift(shift);

    drawRectangle(canvas, front, paint);
    drawRectangle(canvas, back, paint);

    drawLine(canvas, front.topLeft, back.topLeft, paint);

    drawLine(canvas, front.topRight, back.topRight, paint);

    drawLine(canvas, front.bottomLeft, back.bottomLeft, paint);

    drawLine(canvas, front.bottomRight, back.bottomRight, paint);
  }
}
