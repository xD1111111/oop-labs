import 'package:window_manager/window_manager.dart';

import 'window_layout.dart';

import 'dart:async';
import 'dart:io';

import 'messaging.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  await WindowLayout.initialize(WindowRole.object3);
  runApp(const Object3App());
}

class MatrixParser {
  List<List<BigInt>> parse(String text) {
    final lines = text.trim().split(RegExp(r'\r?\n'));

    final matrix = lines.map((line) {
      return line.trim().split(RegExp(r'\s+')).map(BigInt.parse).toList();
    }).toList();

    final n = matrix.length;

    if (n < 1 || n > 20 || matrix.any((row) => row.length != n)) {
      throw const FormatException('Матриця повинна бути квадратною');
    }

    return matrix;
  }
}

class DeterminantCalculator {
  BigInt calculate(List<List<BigInt>> matrix) {
    final n = matrix.length;

    if (n == 1) {
      return matrix[0][0];
    }

    final a = matrix.map((row) => List<BigInt>.from(row)).toList();

    BigInt sign = BigInt.one;
    BigInt previous = BigInt.one;

    for (int k = 0; k < n - 1; k++) {
      int pivot = k;

      while (pivot < n && a[pivot][k] == BigInt.zero) {
        pivot++;
      }

      if (pivot == n) {
        return BigInt.zero;
      }

      if (pivot != k) {
        final temp = a[k];
        a[k] = a[pivot];
        a[pivot] = temp;

        sign = -sign;
      }

      final current = a[k][k];

      for (int i = k + 1; i < n; i++) {
        for (int j = k + 1; j < n; j++) {
          a[i][j] = (a[i][j] * current - a[i][k] * a[k][j]) ~/ previous;
        }

        a[i][k] = BigInt.zero;
      }

      previous = current;
    }

    return sign * a[n - 1][n - 1];
  }
}

class Object3App extends StatelessWidget {
  const Object3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Object3 — Детермінант',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Object3Window(),
    );
  }
}

class Object3Window extends StatefulWidget {
  const Object3Window({super.key});

  @override
  State<Object3Window> createState() => _Object3WindowState();
}

class _Object3WindowState extends State<Object3Window> {
  late final MessageServer _server;
  bool _busy = false;

  @override
  void initState() {
    super.initState();

    _server = MessageServer(port: 56003, onMessage: _handleMessage);

    unawaited(_startServer());
  }

  Future<void> _startServer() async {
    try {
      await _server.start();

      if (!mounted) return;

      setState(() {
        _status = 'Object3 готовий. Порт 56003';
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
        return {'ok': true, 'object': 'Object3'};

      case 'calculate':
        if (_busy) {
          return {'ok': false, 'error': 'Object3 зайнятий'};
        }

        _busy = true;

        try {
          await calculateFromClipboard();

          return {'ok': true, 'determinant': _determinant.toString()};
        } finally {
          _busy = false;
        }

      case 'arrange':
        await WindowLayout.arrange(WindowRole.object3);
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

  final MatrixParser _parser = MatrixParser();

  final DeterminantCalculator _calculator = DeterminantCalculator();

  List<List<BigInt>> _matrix = [];

  BigInt? _determinant;

  String _status = 'Очікування команди від Lab6';

  Future<void> calculateFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);

    final text = data?.text;

    if (text == null || text.trim().isEmpty) {
      throw const FormatException('Буфер обміну порожній');
    }

    final matrix = _parser.parse(text);

    final determinant = _calculator.calculate(matrix);

    if (!mounted) return;

    setState(() {
      _matrix = matrix;
      _determinant = determinant;
      _status = 'Детермінант обчислено';
    });
  }

  Widget _buildMatrix() {
    if (_matrix.isEmpty) {
      return const Center(child: Text('Матрицю ще не отримано'));
    }

    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 25,
          columns: List.generate(
            _matrix.length,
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
        title: const Text('Object3 — Детермінант'),
        backgroundColor: Colors.deepPurple.shade100,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'Обчислення детермінанта',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text('Стан: $_status'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    try {
                      await calculateFromClipboard();
                    } catch (error) {
                      if (!mounted) return;

                      setState(() {
                        _status = 'Помилка: $error';
                        _matrix = [];
                        _determinant = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.calculate),
                  label: const Text('Тестове обчислення'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(child: Center(child: _buildMatrix())),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Результат', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                SelectableText(
                  _determinant == null ? 'Не обчислено' : 'det = $_determinant',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
