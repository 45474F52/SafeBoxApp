import 'package:safebox/core/platform/screenshot_protection.dart';
import 'package:safebox/data/platform/screenshot_protection_impl.dart';

final screenshotProtectionOverride = screenshotProtectionProvider
    .overrideWithValue(ScreenshotProtectionImpl());
