import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/data/hibp/hibp_cache.dart';
import 'package:safebox/data/hibp/hibp_checker_impl.dart';
import 'package:safebox/data/hibp/hibp_client.dart';
import 'package:safebox/domain/security/hibp_checker.dart';

final hibpClientProvider = Provider<HibpClient>((ref) {
  final client = HibpClient();
  ref.onDispose(client.dispose);
  return client;
});

final hibpCacheProvider = Provider<HibpCache>((ref) => HibpCache());

final hibpOverrides = <Override>[
  hibpCheckerProvider.overrideWith(
    (ref) => HibpCheckerImpl(
      client: ref.watch(hibpClientProvider),
      cache: ref.watch(hibpCacheProvider),
    ),
  ),
];
