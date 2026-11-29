import 'package:flutter/material.dart';

import 'shape.dart';
import 'drawing_mixins.dart';

class LineShape extends Shape with LineDrawing {
  const LineShape(super.start, super.end);

  @override
  void draw(Canvas canvas) {
    drawLine(
      canvas,
      start,
      end,
      Paint()
        ..color = Colors.black
        ..strokeWidth = 2,
    );
  }
}
