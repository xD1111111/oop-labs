import 'package:flutter/material.dart';

import 'shape.dart';
import 'drawing_mixins.dart';

class EllipseShape extends Shape with EllipseDrawing {
  const EllipseShape(super.start, super.end);

  @override
  void draw(Canvas canvas) {
    final dx = (end.dx - start.dx).abs();
    final dy = (end.dy - start.dy).abs();

    final rect = Rect.fromLTRB(
      start.dx - dx,
      start.dy - dy,
      start.dx + dx,
      start.dy + dy,
    );

    drawEllipse(
      canvas,
      rect,
      Paint()
        ..color = Colors.black
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }
}
