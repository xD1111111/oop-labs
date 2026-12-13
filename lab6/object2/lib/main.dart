import 'package:window_manager/window_manager.dart';

import 'window_layout.dart';

import 'dart:async';
import 'dart:io';

import 'messaging.dart';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  await WindowLayout.initialize(WindowRole.object2);
  runApp(const Object2App());
}

class MatrixGenerator {
  final Random _random = Random();

  List<List<int>> generate(int n, int min, int max) {
    return List.generate(
      n,
      (_) => List.generate(n, (_) => min + _random.nextInt(max - min + 1)),
    );
  }

  String toText(List<List<int>> matrix) {
    return matrix.map((row) => row.join('\t')).join('\n');
  }
}

class Object2App extends StatelessWidget {
  const Object2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Object2 — Генератор матриці',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const Object2Window(),
    );
  }
}

class Object2Window extends StatefulWidget {
  const Object2Window({super.key});

  @override
  State<Object2Window> createState() => _Object2WindowState();
}

class _Object2WindowState extends State<Object2Window> {
  late final MessageServer _server;
  bool _busy = false;

  @override
  void initState() {
    super.initState();

    _server = MessageServer(port: 56002, onMessage: _handleMessage);

    unawaited(_startServer());
  }

  Future<void> _startServer() async {
    try {
      await _server.start();

      if (!mounted) return;

      setState(() {
        _status = 'Object2 готовий. Порт 56002';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _status = 'Помилка сервера: $error';
      });
    }
  }

  Future<Map<String, dynamic>> _handleMessage(
    Map<String, dynamic> message,
  ) async {
    switch (message['command']) {
      case 'ping':
        return {'ok': true, 'object': 'Object2'};

      case 'generate':
        if (_busy) {
          return {'ok': false, 'error': 'Object2 зайнятий'};
        }

        _busy = true;

        try {
          await generateMatrix(
            message['n'] as int,
            message['min'] as int,
            message['max'] as int,
          );

          return {'ok': true, 'message': 'Матрицю записано в Clipboard'};
        } finally {
          _busy = false;
        }

      case 'arrange':
        await WindowLayout.arrange(WindowRole.object2);
        await windowManager.show();
        return {'ok': true};

      case 'shutdown':
        Timer(const Duration(milliseconds: 500), () => exit(0));

        return {'ok': true};

      default:
        return {'ok': false, 'error': 'Невідома команда'};
    }
  }

  @override
  void dispose() {
    unawaited(_server.close());
    super.dispose();
  }

  final MatrixGenerator _generator = MatrixGenerator();

  List<List<int>> _matrix = [];

  String _status = 'Очікування команди від Lab6';

  int _n = 0;
  int _min = 0;
  int _max = 0;

  Future<void> generateMatrix(int n, int min, int max) async {
    if (n < 1 || n > 20 || min < -1000000 || max > 1000000 || min > max) {
      throw ArgumentError('Некоректні параметри');
    }

    final matrix = _generator.generate(n, min, max);
    final text = _generator.toText(matrix);

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;

    setState(() {
      _n = n;
      _min = min;
      _max = max;
      _matrix = matrix;
      _status = 'Матрицю записано в Clipboard';
    });
  }

  Widget _buildMatrix() {
    if (_matrix.isEmpty) {
      return const Center(child: Text('Матрицю ще не створено'));
    }

    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 30,
          columns: List.generate(
            _n,
            (index) => DataColumn(label: Text('${index + 1}'), numeric: true),
          ),
          rows: _matrix.map((row) {
            return DataRow(
              cells: row.map((value) {
                return DataCell(Text(value.toString()));
              }).toList(),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Object2 — Генератор матриці'),
        backgroundColor: Colors.green.shade100,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Генерування матриці',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (_n > 0)
                  Text(
                    'Розмір: $_n × $_n | '
                    'Min: $_min | Max: $_max',
                  ),
                const SizedBox(height: 10),
                Text('Стан: $_status'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    try {
                      await generateMatrix(3, -5, 10);
                    } catch (error) {
                      if (!mounted) return;
                      setState(() {
                        _status = 'Помилка: $error';
                      });
                    }
                  },
                  icon: const Icon(Icons.grid_on),
                  label: const Text('Тестове генерування'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(child: Center(child: _buildMatrix())),
        ],
      ),
    );
  }
}
