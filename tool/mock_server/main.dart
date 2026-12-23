import 'dart:io';

import 'src/server.dart';

/// Starts a small imitation of the lishogi server, see the README.
Future<void> main(List<String> args) async {
  final portIndex = args.indexOf('--port');
  final port = portIndex >= 0 ? int.parse(args[portIndex + 1]) : 9999;
  final server = await MockServer(log: stdout.writeln).start(port);
  stdout.writeln('Mock server on http://localhost:${server.port}');
}
