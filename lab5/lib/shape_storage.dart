import 'dart:io';

class ShapeStorage {
  static final File _file = File('shapes.txt');

  static String get filePath => _file.absolute.path;

  static void append(String name, double x1, double y1, double x2, double y2) {
    final line = '$name\t$x1\t$y1\t$x2\t$y2\n';

    _file.writeAsStringSync(line, mode: FileMode.append, flush: true);
  }

  static List<String> readAll() {
    if (!_file.existsSync()) {
      return [];
    }

    return _file.readAsLinesSync();
  }

  static void clear() {
    _file.writeAsStringSync('', flush: true);
  }

  static void rewrite(List<String> lines) {
    _file.writeAsStringSync(
      lines.isEmpty ? '' : '${lines.join('\n')}\n',
      flush: true,
    );
  }
}
