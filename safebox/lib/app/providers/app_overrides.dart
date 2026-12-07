import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/app/providers/clipboard_override.dart';
import 'package:safebox/app/providers/crypto_overrides.dart';
import 'package:safebox/app/providers/data_providers.dart';
import 'package:safebox/app/providers/repositories_overrides.dart';
import 'package:safebox/app/providers/screenshot_protection_override.dart';
import 'package:safebox/app/providers/sync_providers.dart';

final List<Override> appOverrides = [
  ...cryptoOverrides,
  ...repositoriesOverrides,
  ...dataProviderOverrides,
  ...syncOverrides,
  clipboardOverride,
  screenshotProtectionOverride,
];
