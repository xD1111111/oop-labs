import 'package:desktop_multi_window/desktop_multi_window.dart';

import 'table_window.dart';

import 'package:flutter/material.dart';

import 'editor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final controller = await WindowController.fromCurrentEngine();

  if (controller.arguments == 'table') {
    runApp(TableWindowApp(controller: controller));
  } else {
    await editorChannel.setMethodCallHandler((call) async {
      if (call.method == 'getRows') {
        return getTableRows();
      }
      if (call.method == 'selectShape') {
        final index = call.arguments as int;
        globalEditor.selectShape(index);
        return true;
      }
      if (call.method == 'deleteShape') {
        final index = call.arguments as int;
        globalEditor.deleteShape(index);
        return true;
      }

      return null;
    });

    globalEditor.loadFromFile();
    runApp(const Lab5App());
  }
}

// Глобальний об'єкт редактора.
// Ініціалізується один раз і використовується в усьому вікні.
final ShapeEditor globalEditor = ShapeEditor.instance;

const editorChannel = WindowMethodChannel(
  'lab5_editor',
  mode: ChannelMode.unidirectional,
);

List<Map<String, dynamic>> getTableRows() {
  return globalEditor.shapes.map((shape) {
    final className = shape.runtimeType.toString();

    final name = switch (className) {
      'PointShape' => 'Крапка',
      'LineShape' => 'Лінія',
      'RectangleShape' => 'Прямокутник',
      'EllipseShape' => 'Еліпс',
      'LineOOShape' => 'Лінія з кружечками',
      'CubeShape' => 'Каркас куба',
      _ => className,
    };

    final end = className == 'PointShape' ? shape.start : shape.end;

    return <String, dynamic>{
      'name': name,
      'x1': shape.start.dx,
      'y1': shape.start.dy,
      'x2': end.dx,
      'y2': end.dy,
    };
  }).toList();
}

class Lab5App extends StatelessWidget {
  const Lab5App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лабораторна робота №5',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const EditorWindow(),
    );
  }
}

class EditorWindow extends StatefulWidget {
  const EditorWindow({super.key});

  @override
  State<EditorWindow> createState() => _EditorWindowState();
}

class _EditorWindowState extends State<EditorWindow> {
  Future<void> _openTable() async {
    final windows = await WindowController.getAll();

    for (final window in windows) {
      if (window.arguments == 'table') {
        await window.show();
        return;
      }
    }

    final controller = await WindowController.create(
      const WindowConfiguration(arguments: 'table', hiddenAtLaunch: true),
    );

    await controller.show();
  }

  Future<void> _closeTable() async {
    final windows = await WindowController.getAll();

    for (final window in windows) {
      if (window.arguments == 'table') {
        await window.hide();
      }
    }
  }

  ShapeEditor get editor => globalEditor;

  @override
  void initState() {
    super.initState();
    editor.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    editor.removeListener(_refresh);
    // Глобальний редактор тут не знищуємо.
    super.dispose();
  }

  void _selectShape(ShapeType type) {
    editor.selectType(type);
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Графічний редактор — Lab5',
      applicationVersion: '1.0',
      children: const [
        Text(
          'Лабораторна робота №5 з ООП.\n'
          'Мова програмування: Dart.\n'
          'Фреймворк: Flutter.\n'
          'Варіант: Ж = 10.\n'
          'Максимум об\'єктів: 110.',
        ),
      ],
    );
  }

  Widget _buildToolbar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.blue.shade50,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Інструменти:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final type in ShapeType.values)
            Tooltip(
              message: type.title,
              child: IconButton(
                tooltip: type.title,
                isSelected: editor.selectedType == type,
                style: IconButton.styleFrom(
                  backgroundColor: editor.selectedType == type
                      ? Colors.blue.shade200
                      : Colors.white,
                  side: BorderSide(
                    color: editor.selectedType == type
                        ? Colors.blue
                        : Colors.grey.shade300,
                  ),
                ),
                onPressed: () => _selectShape(type),
                icon: Icon(type.icon),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenu() {
    return MenuBar(
      children: [
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              onPressed: editor.clear,
              child: const Text('Очистити'),
            ),
            MenuItemButton(
              onPressed: () {
                Navigator.of(context).maybePop();
              },
              child: const Text('Закрити'),
            ),
          ],
          child: const Text('Файл'),
        ),
        SubmenuButton(
          menuChildren: [
            for (final type in ShapeType.values)
              MenuItemButton(
                onPressed: () => _selectShape(type),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 22,
                      child: editor.selectedType == type
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: Colors.blue,
                            )
                          : null,
                    ),
                    Text(type.title),
                  ],
                ),
              ),
          ],
          child: const Text("Об'єкти"),
        ),
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              onPressed: _openTable,
              child: const Text('Відкрити таблицю'),
            ),
            MenuItemButton(
              onPressed: _closeTable,
              child: const Text('Закрити таблицю'),
            ),
          ],
          child: const Text('Таблиця'),
        ),
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              onPressed: _showAbout,
              child: const Text('Про програму'),
            ),
          ],
          child: const Text('Довідка'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Лабораторна №5 — графічний редактор'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Column(
        children: [
          Align(alignment: Alignment.centerLeft, child: _buildMenu()),
          _buildToolbar(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.grey.shade100,
            child: Text(
              'Поточний об\'єкт: ${editor.selectedType.title}  '
              '|  Фігур: ${editor.count}/${ShapeEditor.maxShapes}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.white,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  editor.begin(details.localPosition);
                },
                onPanUpdate: (details) {
                  editor.update(details.localPosition);
                },
                onPanEnd: (details) {
                  final end = editor.preview?.end;
                  if (end != null) {
                    editor.finish(end);
                  }
                },
                onTapDown: (details) {
                  if (editor.selectedType == ShapeType.point) {
                    editor.begin(details.localPosition);
                    editor.finish(details.localPosition);
                  }
                },
                child: CustomPaint(
                  painter: DrawingPainter(editor),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
