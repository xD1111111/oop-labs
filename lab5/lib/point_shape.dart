import 'package:flutter/material.dart';

import 'shape.dart';

class PointShape extends Shape {
  const PointShape(super.start, super.end);

  @override
  void draw(Canvas canvas) {
    canvas.drawCircle(start, 3, Paint()..color = Colors.black);
  }
}
