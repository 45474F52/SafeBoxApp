import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/platform/privacy_cover.dart';
import 'package:safebox/data/platform/privacy_cover_impl.dart';

final privacyCoverProvider = Provider<PrivacyCover>(
  (ref) => PrivacyCoverImpl(),
);
