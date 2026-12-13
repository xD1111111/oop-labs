import 'dart:async';
import 'dart:io';

import 'messaging.dart';

class ProcessManager {
  static const int object2Port = 56002;
  static const int object3Port = 56003;

  Future<bool> isRunning(int port, String objectName) async {
    try {
      final response = await MessageClient.send(port, {'command': 'ping'});

      return response['ok'] == true && response['object'] == objectName;
    } catch (_) {
      return false;
    }
  }

  Directory _findLabDirectory() {
    var directory = File(Platform.resolvedExecutable).parent;

    while (true) {
      final path = directory.path;

      if (Directory('$path/manager').existsSync() &&
          Directory('$path/object2').existsSync() &&
          Directory('$path/object3').existsSync()) {
        return directory;
      }

      final parent = directory.parent;

      if (parent.path == directory.path) {
        break;
      }

      directory = parent;
    }

    throw StateError('Папку lab6 не знайдено');
  }

  Future<void> ensureRunning(
    String project,
    String objectName,
    int port,
    void Function(String) log,
  ) async {
    if (await isRunning(port, objectName)) {
      await sendCommand(port, {'command': 'arrange'});
      log('$objectName вже запущено');
      return;
    }

    final root = _findLabDirectory();

    final executable = File(
      '${root.path}/$project/'
      'build/windows/x64/runner/Debug/$project.exe',
    );

    if (!executable.existsSync()) {
      throw StateError('Файл не знайдено: ${executable.path}');
    }

    log('Запуск $objectName...');

    await Process.start(
      executable.path,
      [],
      workingDirectory: executable.parent.path,
      mode: ProcessStartMode.detached,
    );

    for (int i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));

      if (await isRunning(port, objectName)) {
        log('$objectName готовий до роботи');
        return;
      }
    }

    throw StateError('$objectName не відповідає після запуску');
  }

  Future<Map<String, dynamic>> sendCommand(
    int port,
    Map<String, dynamic> command,
  ) async {
    final response = await MessageClient.send(port, command);

    if (response['ok'] != true) {
      throw StateError(response['error']?.toString() ?? 'Невідома помилка');
    }

    return response;
  }

  Future<void> shutdownAll() async {
    for (final entry in {
      object2Port: 'Object2',
      object3Port: 'Object3',
    }.entries) {
      try {
        if (await isRunning(entry.key, entry.value)) {
          await sendCommand(entry.key, {'command': 'shutdown'});
        }
      } catch (_) {}
    }
  }
}
