sealed class SyncException implements Exception {
  const SyncException();

  @override
  String toString() => runtimeType.toString();
}

final class SyncNetworkException extends SyncException {
  const SyncNetworkException();
}

final class SyncTimeoutException extends SyncException {
  const SyncTimeoutException();
}

/// Битый JSON/поля/несовпадение fingerprint.
final class SyncProtocolException extends SyncException {
  const SyncProtocolException();
}

final class SyncCryptoException extends SyncException {
  const SyncCryptoException();
}

final class SyncStorageException extends SyncException {
  const SyncStorageException();
}

/// SyncService не запущен (locked / не стартовал).
final class SyncNotRunningException extends SyncException {
  const SyncNotRunningException();
}

/// Пир не доверен: нужен SAS-обряд через UI, тихий reconnect невозможен.
final class SyncNotTrustedException extends SyncException {
  const SyncNotTrustedException();
}

final class SyncPairingExpiredException extends SyncException {
  const SyncPairingExpiredException();
}

final class SyncPairingRejectedException extends SyncException {
  const SyncPairingRejectedException();
}

/// Слишком много незавершённых сопряжений.
final class SyncPairingBusyException extends SyncException {
  const SyncPairingBusyException();
}

final class SyncSasMismatchException extends SyncException {
  const SyncSasMismatchException();
}

/// На той стороне нет живого канала (перезапуск приложения).
final class SyncNoSessionException extends SyncException {
  const SyncNoSessionException();
}

final class SyncUnknownException extends SyncException {
  const SyncUnknownException();
}

final class SyncBusyException extends SyncException {
  const SyncBusyException();
}

final class SyncPayloadTooLargeException extends SyncException {
  const SyncPayloadTooLargeException();
}

/// Обрыв посреди обмена: данные сохранены, курсоры не сдвинуты.
final class SyncInterruptException extends SyncException {
  const SyncInterruptException();
}

final class SyncTrustRevokedException extends SyncException {
  const SyncTrustRevokedException();
}

/// Autofill-запрос отклонён принимающей стороной (выключено/не подтверждено).
/// Доверие к пиру не меняется.
final class SyncAutofillDeniedException extends SyncException {
  const SyncAutofillDeniedException();
}

/// Коды на проводе (HTTP-тело {"error": code}).
abstract final class SyncErrorCode {
  static const protocol = 'protocol';
  static const busy = 'busy';
  static const expired = 'expired';
  static const rejected = 'rejected';
  static const sasMismatch = 'sas_mismatch';
  static const noSession = 'no_session';
  static const notTrusted = 'not_trusted';
  static const crypto = 'crypto';
  static const storage = 'storage';
  static const unavailable = 'unavailable';
  static const internal = 'internal';
  static const syncBusy = 'sync_busy';
  static const tooLarge = 'too_large';
  static const interrupted = 'interrupted';
  static const trustRevoked = 'trust_revoked';
  static const autofillDenied = 'autofill_denied';
}

SyncException syncExceptionFromCode(String? code) => switch (code) {
  SyncErrorCode.protocol => const SyncProtocolException(),
  SyncErrorCode.busy => const SyncPairingBusyException(),
  SyncErrorCode.expired => const SyncPairingExpiredException(),
  SyncErrorCode.rejected => const SyncPairingRejectedException(),
  SyncErrorCode.sasMismatch => const SyncSasMismatchException(),
  SyncErrorCode.noSession => const SyncNoSessionException(),
  SyncErrorCode.notTrusted => const SyncNotTrustedException(),
  SyncErrorCode.crypto => const SyncCryptoException(),
  SyncErrorCode.storage => const SyncStorageException(),
  SyncErrorCode.unavailable => const SyncNetworkException(),
  SyncErrorCode.syncBusy => const SyncBusyException(),
  SyncErrorCode.tooLarge => const SyncPayloadTooLargeException(),
  SyncErrorCode.interrupted => const SyncInterruptException(),
  SyncErrorCode.autofillDenied => const SyncAutofillDeniedException(),
  _ => const SyncUnknownException(),
};

String syncErrorCode(SyncException e) => switch (e) {
  SyncProtocolException() => SyncErrorCode.protocol,
  SyncPairingBusyException() => SyncErrorCode.busy,
  SyncPairingExpiredException() => SyncErrorCode.expired,
  SyncPairingRejectedException() => SyncErrorCode.rejected,
  SyncSasMismatchException() => SyncErrorCode.sasMismatch,
  SyncNoSessionException() => SyncErrorCode.noSession,
  SyncNotTrustedException() => SyncErrorCode.notTrusted,
  SyncCryptoException() => SyncErrorCode.crypto,
  SyncStorageException() => SyncErrorCode.storage,
  SyncNetworkException() ||
  SyncTimeoutException() ||
  SyncNotRunningException() => SyncErrorCode.unavailable,
  SyncUnknownException() => SyncErrorCode.internal,
  SyncBusyException() => SyncErrorCode.syncBusy,
  SyncPayloadTooLargeException() => SyncErrorCode.tooLarge,
  SyncInterruptException() => SyncErrorCode.interrupted,
  SyncTrustRevokedException() => SyncErrorCode.trustRevoked,
  SyncAutofillDeniedException() => SyncErrorCode.autofillDenied,
};

int syncErrorHttpStatus(SyncException e) => switch (e) {
  SyncProtocolException() || SyncCryptoException() => 400,
  SyncPairingRejectedException() ||
  SyncSasMismatchException() ||
  SyncAutofillDeniedException() ||
  SyncNotTrustedException() => 403,
  SyncNoSessionException() => 409,
  SyncPairingExpiredException() => 410,
  SyncPairingBusyException() => 429,
  SyncNetworkException() ||
  SyncTimeoutException() ||
  SyncNotRunningException() => 503,
  SyncStorageException() || SyncUnknownException() => 500,
  SyncBusyException() => 429,
  SyncPayloadTooLargeException() => 413,
  SyncInterruptException() => 503,
  SyncTrustRevokedException() => 403,
};

/// Ключ ARB-строки; локализованный текст живёт в features/sync/application.
String syncErrorMessageKey(SyncException e) => switch (e) {
  SyncNetworkException() => 'syncErrorNetwork',
  SyncTimeoutException() => 'syncErrorTimeout',
  SyncProtocolException() => 'syncErrorProtocol',
  SyncCryptoException() => 'syncErrorCrypto',
  SyncStorageException() => 'syncErrorStorage',
  SyncNotRunningException() => 'syncErrorNotRunning',
  SyncNotTrustedException() => 'syncErrorNotTrusted',
  SyncPairingExpiredException() => 'syncErrorPairingExpired',
  SyncPairingRejectedException() => 'syncErrorPairingRejected',
  SyncPairingBusyException() => 'syncErrorPairingBusy',
  SyncSasMismatchException() => 'syncErrorSasMismatch',
  SyncNoSessionException() => 'syncErrorNoSession',
  SyncUnknownException() => 'syncErrorUnknown',
  SyncBusyException() => 'syncErrorBusy',
  SyncPayloadTooLargeException() => 'syncErrorTooLarge',
  SyncInterruptException() => 'syncErrorInterrupted',
  SyncTrustRevokedException() => 'syncErrorTrustRevoked',
  SyncAutofillDeniedException() => 'syncErrorAutofillDenied',
};
