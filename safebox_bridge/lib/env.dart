abstract final class Env {
  static late final int _port;
  static late final int _appPort;

  static void load(List<String> args) {
    for (int i = 0; i < args.length; i++) {
      if (i + 1 < args.length) {
        if (args[i] == '--port') {
          _port = int.parse(args[i + 1]);
        } else if (args[i] == '--appPort') {
          _appPort = int.parse(args[i + 1]);
        }
      }
    }
  }

  static int get port => _port;
  static int get appPort => _appPort;
}
