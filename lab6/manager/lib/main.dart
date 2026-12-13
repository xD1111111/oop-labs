import 'package:window_manager/window_manager.dart';

import 'window_layout.dart';
import 'process_manager.dart';

import 'package:flutter/material.dart';

Future<void> main() async {
  await WindowLayout.initialize(WindowRole.manager);
  runApp(const Lab6App());
}

class Lab6App extends StatelessWidget {
  const Lab6App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лабораторна робота №6',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ManagerWindow(),
    );
  }
}

class MatrixParameters {
  final int n;
  final int min;
  final int max;

  const MatrixParameters({
    required this.n,
    required this.min,
    required this.max,
  });
}

class ParametersDialog extends StatefulWidget {
  const ParametersDialog({super.key});

  @override
  State<ParametersDialog> createState() => _ParametersDialogState();
}

class _ParametersDialogState extends State<ParametersDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nController = TextEditingController(text: '3');
  final _minController = TextEditingController(text: '-5');
  final _maxController = TextEditingController(text: '10');

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      MatrixParameters(
        n: int.parse(_nController.text),
        min: int.parse(_minController.text),
        max: int.parse(_maxController.text),
      ),
    );
  }

  @override
  void dispose() {
    _nController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Параметри матриці'),
      content: SizedBox(
        width: 320,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Розмір матриці n',
                  helperText: 'Від 1 до 20',
                ),
                validator: (value) {
                  final n = int.tryParse(value ?? '');

                  if (n == null || n < 1 || n > 20) {
                    return 'Введіть число від 1 до 20';
                  }

                  return null;
                },
              ),
              TextFormField(
                controller: _minController,
                decoration: const InputDecoration(labelText: 'Min'),
                validator: (value) {
                  final number = int.tryParse(value ?? '');

                  if (number == null || number.abs() > 1000000) {
                    return 'Введіть ціле число до ±1000000';
                  }

                  return null;
                },
              ),
              TextFormField(
                controller: _maxController,
                decoration: const InputDecoration(labelText: 'Max'),
                validator: (value) {
                  final max = int.tryParse(value ?? '');
                  final min = int.tryParse(_minController.text);

                  if (max == null || max.abs() > 1000000) {
                    return 'Введіть ціле число до ±1000000';
                  }

                  if (min != null && max < min) {
                    return 'Max не може бути меншим за Min';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Скасувати'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Виконати')),
      ],
    );
  }
}

class ManagerWindow extends StatefulWidget {
  const ManagerWindow({super.key});

  @override
  State<ManagerWindow> createState() => _ManagerWindowState();
}

class _ManagerWindowState extends State<ManagerWindow> with WindowListener {
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    windowManager.setPreventClose(true);
  }

  @override
  void onWindowClose() async {
    if (_closing || _busy) return;

    _closing = true;

    try {
      await _processManager.shutdownAll();

      await Future<void>.delayed(const Duration(milliseconds: 600));
    } finally {
      await windowManager.destroy();
    }
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  final ProcessManager _processManager = ProcessManager();
  bool _busy = false;

  final List<String> _messages = [];

  String _status = 'Очікування завдання';

  void _addMessage(String message) {
    if (!mounted) return;
    final time = DateTime.now().toLocal().toString().substring(11, 19);

    setState(() {
      _messages.add('[$time] $message');
    });
  }

  Future<void> _runTask() async {
    if (_busy || _closing) return;

    final parameters = await showDialog<MatrixParameters>(
      context: context,
      builder: (_) => const ParametersDialog(),
    );

    if (!mounted || parameters == null || _busy) return;

    setState(() {
      _busy = true;
      _status = 'Виконання завдання';
    });

    _addMessage(
      'Lab6: n = ${parameters.n}, '
      'Min = ${parameters.min}, '
      'Max = ${parameters.max}',
    );

    try {
      await _processManager.ensureRunning(
        'object2',
        'Object2',
        ProcessManager.object2Port,
        _addMessage,
      );

      await _processManager.ensureRunning(
        'object3',
        'Object3',
        ProcessManager.object3Port,
        _addMessage,
      );

      await windowManager.focus();

      _addMessage('Lab6 -> Object2: generate');

      await _processManager.sendCommand(ProcessManager.object2Port, {
        'command': 'generate',
        'n': parameters.n,
        'min': parameters.min,
        'max': parameters.max,
      });

      _addMessage('Object2 -> Lab6: матрицю створено');
      _addMessage('Матрицю записано в Clipboard');
      _addMessage('Lab6 -> Object3: calculate');

      final response = await _processManager.sendCommand(
        ProcessManager.object3Port,
        {'command': 'calculate'},
      );

      _addMessage('Object3 -> Lab6: det = ${response['determinant']}');

      if (!mounted) return;

      setState(() {
        _status = 'Завдання успішно виконано';
      });
    } catch (error) {
      if (!mounted) return;

      _addMessage('Помилка: $error');

      setState(() {
        _status = 'Помилка виконання';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Lab6 — Менеджер',
      applicationVersion: '1.0',
      children: const [
        Text('Лабораторна робота №6 з ООП'),
        Text('Номер у журналі: 9'),
        Text('Варіант: 1'),
        Text('Реалізація: Dart / Flutter'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Лабораторна №6 — Менеджер'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: MenuBar(
              children: [
                SubmenuButton(
                  menuChildren: [
                    MenuItemButton(
                      onPressed: _busy ? null : _runTask,
                      child: const Text('Виконати завдання'),
                    ),
                    MenuItemButton(
                      onPressed: () {
                        setState(() {
                          _messages.clear();
                        });
                      },
                      child: const Text('Очистити журнал'),
                    ),
                  ],
                  child: const Text('Робота'),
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'Обчислення детермінанта матриці',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text('Варіант 1 | Ж = 9'),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy ? null : _runTask,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Виконати завдання'),
                ),
                const SizedBox(height: 16),
                Text('Стан: $_status'),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              'Журнал повідомлень',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(_messages[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
