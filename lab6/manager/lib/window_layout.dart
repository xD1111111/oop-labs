import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'package:screen_retriever/screen_retriever.dart';

enum WindowRole { manager, object2, object3 }

class WindowLayout {
  static Future<void> initialize(WindowRole role) async {
    WidgetsFlutterBinding.ensureInitialized();

    await windowManager.ensureInitialized();

    const options = WindowOptions(minimumSize: Size(300, 250), center: false);

    await windowManager.waitUntilReadyToShow(options, () async {
      await arrange(role);
      await windowManager.show();

      if (role == WindowRole.manager) {
        await windowManager.focus();
      }
    });
  }

  static Future<void> arrange(WindowRole role) async {
    final display = await screenRetriever.getPrimaryDisplay();

    final size = display.visibleSize ?? display.size;
    final origin = display.visiblePosition ?? Offset.zero;

    const gap = 8.0;

    final leftWidth = (size.width - gap * 3) * 0.45;
    final rightWidth = size.width - leftWidth - gap * 3;
    final fullHeight = size.height - gap * 2;
    final halfHeight = (fullHeight - gap) / 2;

    final left = origin.dx + gap;
    final top = origin.dy + gap;
    final right = left + leftWidth + gap;

    final Rect bounds;

    switch (role) {
      case WindowRole.manager:
        bounds = Rect.fromLTWH(left, top, leftWidth, fullHeight);

      case WindowRole.object2:
        bounds = Rect.fromLTWH(right, top, rightWidth, halfHeight);

      case WindowRole.object3:
        bounds = Rect.fromLTWH(
          right,
          top + halfHeight + gap,
          rightWidth,
          halfHeight,
        );
    }

    await windowManager.setBounds(bounds);
  }
}
