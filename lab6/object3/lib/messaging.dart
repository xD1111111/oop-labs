import 'dart:async';
import 'dart:convert';
import 'dart:io';

class MessageServer {
  final int port;

  final Future<Map<String, dynamic>> Function(Map<String, dynamic> message)
  onMessage;

  ServerSocket? _server;

  MessageServer({required this.port, required this.onMessage});

  Future<void> start() async {
    _server = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);

    _server!.listen((socket) {
      unawaited(_handle(socket));
    });
  }

  Future<void> _handle(Socket socket) async {
    try {
      final line = await socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .first
          .timeout(const Duration(seconds: 10));

      final message = Map<String, dynamic>.from(jsonDecode(line) as Map);

      final response = await onMessage(message);

      socket.writeln(jsonEncode(response));
      await socket.flush();
    } catch (error) {
      try {
        socket.writeln(jsonEncode({'ok': false, 'error': error.toString()}));

        await socket.flush();
      } catch (_) {}
    } finally {
      socket.destroy();
    }
  }

  Future<void> close() async {
    await _server?.close();
  }
}

class MessageClient {
  static Future<Map<String, dynamic>> send(
    int port,
    Map<String, dynamic> message,
  ) async {
    final socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      port,
      timeout: const Duration(seconds: 3),
    );

    try {
      socket.writeln(jsonEncode(message));
      await socket.flush();

      final line = await socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .first
          .timeout(const Duration(seconds: 10));

      return Map<String, dynamic>.from(jsonDecode(line) as Map);
    } finally {
      socket.destroy();
    }
  }
}
