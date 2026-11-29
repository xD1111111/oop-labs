import 'package:flutter/material.dart';

mixin LineDrawing {
  void drawLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    canvas.drawLine(a, b, paint);
  }
}

mixin EllipseDrawing {
  void drawEllipse(Canvas canvas, Rect rect, Paint paint) {
    canvas.drawOval(rect, paint);
  }
}

mixin RectangleDrawing {
  void drawRectangle(Canvas canvas, Rect rect, Paint paint) {
    canvas.drawRect(rect, paint);
  }
}
