import 'package:flutter/material.dart';

abstract class Shape {
  final Offset start;
  final Offset end;

  const Shape(this.start, this.end);

  void draw(Canvas canvas);
}
