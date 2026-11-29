import 'dart:async';

import 'package:flutter/material.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';

import 'my_table.dart';

class TableWindowApp extends StatefulWidget {
  final WindowController controller;

  const TableWindowApp({super.key, required this.controller});

  @override
  State<TableWindowApp> createState() => _TableWindowAppState();
}

class _TableWindowAppState extends State<TableWindowApp> {
  static const channel = WindowMethodChannel(
    'lab5_editor',
    mode: ChannelMode.unidirectional,
  );

  List<TableRowData> _rows = [];
  int? _selectedIndex;
  Timer? _timer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    _refreshRows();

    _timer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _refreshRows(),
    );
  }

  Future<void> _refreshRows() async {
    if (_loading) return;
    _loading = true;

    try {
      final result = await channel.invokeMethod<List<dynamic>>('getRows');

      if (!mounted || result == null) return;

      final rows = result.map((item) {
        final data = Map<String, dynamic>.from(item as Map);

        return TableRowData(
          name: data['name'] as String,
          x1: (data['x1'] as num).toDouble(),
          y1: (data['y1'] as num).toDouble(),
          x2: (data['x2'] as num).toDouble(),
          y2: (data['y2'] as num).toDouble(),
        );
      }).toList();

      setState(() {
        _rows = rows;

        if (_selectedIndex != null && _selectedIndex! >= _rows.length) {
          _selectedIndex = null;
        }
      });
    } catch (error) {
      debugPrint('Table synchronization: $error');
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Таблиця об'єктів",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: MyTable(
        rows: _rows,
        selectedIndex: _selectedIndex,
        onSelect: (index) async {
          await channel.invokeMethod<bool>('selectShape', index);

          if (!mounted) return;

          setState(() {
            _selectedIndex = index;
          });
        },
        onDelete: (index) async {
          await channel.invokeMethod<bool>('deleteShape', index);

          if (!mounted) return;

          setState(() {
            _selectedIndex = null;
          });

          await _refreshRows();
        },
        onClose: () async {
          await widget.controller.hide();
        },
      ),
    );
  }
}
