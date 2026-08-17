import 'package:safebox/app/l10n/app_localizations.dart';

enum ImportConflictResolution {
  refuseBoth,
  keepOld,
  acceptNew;

  static String translate(ImportConflictResolution item, AppLocalizations strings) {
    return switch (item) {
      ImportConflictResolution.refuseBoth => strings.resolutionRefuseBoth,
      ImportConflictResolution.keepOld => strings.resolutionKeepOld,
      ImportConflictResolution.acceptNew => strings.resolutionAcceptNew,
    };
  }
}