import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/app/providers/bindings.dart';

/// Единая точка сборки overrides для ProviderScope.
/// appSupportDirProvider override'ится в main.dart (единственное исключение).
final List<Override> appOverrides = <Override>[...bindings];
