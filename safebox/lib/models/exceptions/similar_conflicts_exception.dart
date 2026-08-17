// ignore_for_file: unnecessary_this

import 'package:safebox/app/l10n/app_localizations.dart';

class SimilarConflictsException implements Exception {
  late final String _message;

  SimilarConflictsException(AppLocalizations strings) {
    this._message = strings.conflictsSimilarError;
  }

  SimilarConflictsException.custom(String message) {
    this._message = message;
  }

  String get message => _message;
  
  @override
  String toString() => message;
}