import 'package:flutter/material.dart';

import 'shape.dart';
import 'drawing_mixins.dart';

class LineOOShape extends Shape with LineDrawing, EllipseDrawing {
  const LineOOShape(super.start, super.end);

  @override
  void draw(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.deepPurple
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    drawLine(canvas, start, end, paint);

    const radius = 7.0;

    drawEllipse(canvas, Rect.fromCircle(center: start, radius: radius), paint);

    drawEllipse(canvas, Rect.fromCircle(center: end, radius: radius), paint);
  }
}
