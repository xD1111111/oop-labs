import 'package:flutter/material.dart';

import 'shape_storage.dart';

import 'shape.dart';
import 'point_shape.dart';
import 'line_shape.dart';
import 'rectangle_shape.dart';
import 'ellipse_shape.dart';
import 'line_oo_shape.dart';
import 'cube_shape.dart';

enum ShapeType { point, line, rectangle, ellipse, lineOO, cube }

extension ShapeTypeInfo on ShapeType {
  String get title {
    switch (this) {
      case ShapeType.point:
        return 'Крапка';
      case ShapeType.line:
        return 'Лінія';
      case ShapeType.rectangle:
        return 'Прямокутник';
      case ShapeType.ellipse:
        return 'Еліпс';
      case ShapeType.lineOO:
        return 'Лінія з кружечками';
      case ShapeType.cube:
        return 'Каркас куба';
    }
  }

  IconData get icon {
    switch (this) {
      case ShapeType.point:
        return Icons.circle;
      case ShapeType.line:
        return Icons.show_chart;
      case ShapeType.rectangle:
        return Icons.crop_square;
      case ShapeType.ellipse:
        return Icons.circle_outlined;
      case ShapeType.lineOO:
        return Icons.linear_scale;
      case ShapeType.cube:
        return Icons.view_in_ar;
    }
  }
}

class ShapeEditor extends ChangeNotifier {
  ShapeEditor._();

  static final ShapeEditor _instance = ShapeEditor._();

  static ShapeEditor get instance => _instance;

  static const int maxShapes = 110;

  // Колекція фіксованого розміру.
  final List<Shape?> _shapes = List<Shape?>.filled(
    maxShapes,
    null,
    growable: false,
  );

  int _count = 0;
  ShapeType _selectedType = ShapeType.point;

  Offset? _start;
  Offset? _current;

  int get count => _count;
  ShapeType get selectedType => _selectedType;
  bool get isFull => _count >= maxShapes;

  Iterable<Shape> get shapes => _shapes.take(_count).whereType<Shape>();

  Shape? get preview {
    if (_start == null || _current == null) {
      return null;
    }

    return _createShape(_selectedType, _start!, _current!);
  }

  void selectType(ShapeType type) {
    _selectedType = type;
    _start = null;
    _current = null;
    notifyListeners();
  }

  void begin(Offset position) {
    if (isFull) return;

    _start = position;
    _current = position;
    notifyListeners();
  }

  void update(Offset position) {
    if (_start == null) return;

    _current = position;
    notifyListeners();
  }

  void finish(Offset position) {
    if (_start == null || isFull) return;

    final shape = _createShape(
      _selectedType,
      _start!,
      _selectedType == ShapeType.point ? _start! : position,
    );

    ShapeStorage.append(
      shape.runtimeType.toString(),
      shape.start.dx,
      shape.start.dy,
      shape.end.dx,
      shape.end.dy,
    );

    _shapes[_count] = shape;
    _count++;

    _start = null;
    _current = null;

    notifyListeners();
  }

  int? _selectedIndex;

  int? get selectedIndex => _selectedIndex;

  void selectShape(int index) {
    if (index < 0 || index >= _count) return;

    _selectedIndex = index;
    notifyListeners();
  }

  void deleteShape(int index) {
    if (index < 0 || index >= _count) return;

    final remaining = shapes.toList()..removeAt(index);

    ShapeStorage.rewrite(
      remaining.map((shape) {
        return '${shape.runtimeType}\t'
            '${shape.start.dx}\t'
            '${shape.start.dy}\t'
            '${shape.end.dx}\t'
            '${shape.end.dy}';
      }).toList(),
    );

    for (int i = index; i < _count - 1; i++) {
      _shapes[i] = _shapes[i + 1];
    }

    _count--;
    _shapes[_count] = null;
    _selectedIndex = null;

    notifyListeners();
  }

  void loadFromFile() {
    final lines = ShapeStorage.readAll();
    final loaded = <Shape>[];

    for (final line in lines) {
      if (loaded.length >= maxShapes) break;

      final parts = line.split('\t');

      if (parts.length != 5) continue;

      final type = switch (parts[0]) {
        'PointShape' => ShapeType.point,
        'LineShape' => ShapeType.line,
        'RectangleShape' => ShapeType.rectangle,
        'EllipseShape' => ShapeType.ellipse,
        'LineOOShape' => ShapeType.lineOO,
        'CubeShape' => ShapeType.cube,
        _ => null,
      };

      if (type == null) continue;

      final x1 = double.tryParse(parts[1]);
      final y1 = double.tryParse(parts[2]);
      final x2 = double.tryParse(parts[3]);
      final y2 = double.tryParse(parts[4]);

      if (x1 == null || y1 == null || x2 == null || y2 == null) {
        continue;
      }

      if (!x1.isFinite || !y1.isFinite || !x2.isFinite || !y2.isFinite) {
        continue;
      }

      loaded.add(_createShape(type, Offset(x1, y1), Offset(x2, y2)));
    }

    for (int i = 0; i < maxShapes; i++) {
      _shapes[i] = null;
    }

    _count = loaded.length;

    for (int i = 0; i < _count; i++) {
      _shapes[i] = loaded[i];
    }

    _selectedIndex = null;
    _start = null;
    _current = null;

    notifyListeners();
  }

  void clear() {
    ShapeStorage.clear();

    for (int i = 0; i < _count; i++) {
      _shapes[i] = null;
    }

    _count = 0;
    _start = null;
    _current = null;
    _selectedIndex = null;
    notifyListeners();
  }

  Shape _createShape(ShapeType type, Offset start, Offset end) {
    switch (type) {
      case ShapeType.point:
        return PointShape(start, end);
      case ShapeType.line:
        return LineShape(start, end);
      case ShapeType.rectangle:
        return RectangleShape(start, end);
      case ShapeType.ellipse:
        return EllipseShape(start, end);
      case ShapeType.lineOO:
        return LineOOShape(start, end);
      case ShapeType.cube:
        return CubeShape(start, end);
    }
  }
}

// Малювання пунктирного контуру.
void drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
  const dashLength = 8.0;
  const gapLength = 5.0;

  final delta = end - start;
  final distance = delta.distance;

  if (distance == 0) return;

  final direction = delta / distance;

  double current = 0;

  while (current < distance) {
    final dashEnd = (current + dashLength).clamp(0.0, distance);

    canvas.drawLine(
      start + direction * current,
      start + direction * dashEnd,
      paint,
    );

    current += dashLength + gapLength;
  }
}

// Пунктирний контур прямокутника.
void drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
  drawDashedLine(canvas, rect.topLeft, rect.topRight, paint);
  drawDashedLine(canvas, rect.topRight, rect.bottomRight, paint);
  drawDashedLine(canvas, rect.bottomRight, rect.bottomLeft, paint);
  drawDashedLine(canvas, rect.bottomLeft, rect.topLeft, paint);
}

// Пунктирний контур еліпса.
void drawDashedOval(Canvas canvas, Rect rect, Paint paint) {
  final path = Path()..addOval(rect);

  for (final metric in path.computeMetrics()) {
    double distance = 0;

    while (distance < metric.length) {
      final end = (distance + 8.0).clamp(0.0, metric.length);

      canvas.drawPath(metric.extractPath(distance, end), paint);

      distance += 13.0;
    }
  }
}

class DrawingPainter extends CustomPainter {
  final ShapeEditor editor;

  DrawingPainter(this.editor) : super(repaint: editor);

  @override
  void paint(Canvas canvas, Size size) {
    // Спочатку відображаємо завершені фігури.

    final index = editor.selectedIndex;
    final shapes = editor.shapes.toList();

    if (index != null && index >= 0 && index < shapes.length) {
      final shape = shapes[index];

      Rect bounds = Rect.fromPoints(shape.start, shape.end);

      if (shape is EllipseShape) {
        final dx = (shape.end.dx - shape.start.dx).abs();
        final dy = (shape.end.dy - shape.start.dy).abs();

        bounds = Rect.fromCenter(
          center: shape.start,
          width: dx * 2,
          height: dy * 2,
        );
      } else if (shape is CubeShape) {
        final back = bounds.shift(
          Offset(bounds.width * 0.25, -bounds.height * 0.25),
        );

        bounds = bounds.expandToInclude(back);
      }

      final selectionPaint = Paint()
        ..color = Colors.orange
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      drawDashedRect(canvas, bounds.inflate(12), selectionPaint);
    }

    final preview = editor.preview;
    if (preview == null) return;

    // У лабораторній №4 попередній контур пунктирний.
    // Колір зберігаємо синім, як у лабораторній №3.
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (preview is PointShape) {
      canvas.drawCircle(preview.start, 3, paint);
    } else if (preview is LineShape) {
      drawDashedLine(canvas, preview.start, preview.end, paint);
    } else if (preview is RectangleShape) {
      drawDashedRect(
        canvas,
        Rect.fromPoints(preview.start, preview.end),
        paint,
      );
    } else if (preview is EllipseShape) {
      final dx = (preview.end.dx - preview.start.dx).abs();
      final dy = (preview.end.dy - preview.start.dy).abs();

      drawDashedOval(
        canvas,
        Rect.fromLTRB(
          preview.start.dx - dx,
          preview.start.dy - dy,
          preview.start.dx + dx,
          preview.start.dy + dy,
        ),
        paint,
      );
    } else if (preview is LineOOShape) {
      drawDashedLine(canvas, preview.start, preview.end, paint);

      const radius = 7.0;

      drawDashedOval(
        canvas,
        Rect.fromCircle(center: preview.start, radius: radius),
        paint,
      );

      drawDashedOval(
        canvas,
        Rect.fromCircle(center: preview.end, radius: radius),
        paint,
      );
    } else if (preview is CubeShape) {
      final front = Rect.fromPoints(preview.start, preview.end);

      final shift = Offset(front.width * 0.25, -front.height * 0.25);

      final back = front.shift(shift);

      drawDashedRect(canvas, front, paint);
      drawDashedRect(canvas, back, paint);

      drawDashedLine(canvas, front.topLeft, back.topLeft, paint);

      drawDashedLine(canvas, front.topRight, back.topRight, paint);

      drawDashedLine(canvas, front.bottomLeft, back.bottomLeft, paint);

      drawDashedLine(canvas, front.bottomRight, back.bottomRight, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    return oldDelegate.editor != editor;
  }
}
