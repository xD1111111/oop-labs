import 'package:flutter/material.dart';

import 'shape.dart';
import 'drawing_mixins.dart';

class RectangleShape extends Shape with RectangleDrawing {
  const RectangleShape(super.start, super.end);

  @override
  void draw(Canvas canvas) {
    final rect = Rect.fromPoints(start, end);

    drawRectangle(
      canvas,
      rect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );

    drawRectangle(
      canvas,
      rect,
      Paint()
        ..color = Colors.black
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }
}
