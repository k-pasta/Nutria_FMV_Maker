// Starts the voting server: on $PORT (8080 by default), with the phone page
// from $WEB_DIR (./web by default).
import 'dart:io';

import 'package:nutria_fmv_server/voting_server.dart';

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final web = Platform.environment['WEB_DIR'] ?? 'web';
  final server = await VotingServer(webDir: web).serve(port: port);
  stdout.writeln('Nutria FMV voting server on port ${server.port}');
}
