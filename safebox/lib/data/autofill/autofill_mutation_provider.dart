import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/data/platform/autofill_sync_channel.dart';

final autofillMutationProvider = Provider<void Function()>((ref) {
  final sync = ref.read(autofillSyncProvider);
  return () => unawaited(sync.invalidateCache());
});
