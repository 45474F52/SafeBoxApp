import 'dart:async';

import 'package:safebox_bridge/autofill_server.dart';
import 'package:safebox_bridge/env.dart';

void main(List<String> arguments) {
  Env.load(arguments);
  final server = AutofillServer();
  unawaited(server.start());
  print('Autofill server started!');
}
