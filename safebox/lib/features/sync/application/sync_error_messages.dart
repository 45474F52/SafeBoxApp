import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/sync_result.dart';

String syncErrorMessage(AppLocalizations l10n, SyncException e) =>
    syncMessageByKey(l10n, syncErrorMessageKey(e));

String syncResultMessage(AppLocalizations l10n, SyncResult result) =>
    syncMessageByKey(l10n, result.message);

String syncMessageByKey(AppLocalizations l10n, String key) => switch (key) {
  'syncErrorNetwork' => l10n.syncErrorNetwork,
  'syncErrorTimeout' => l10n.syncErrorTimeout,
  'syncErrorProtocol' => l10n.syncErrorProtocol,
  'syncErrorCrypto' => l10n.syncErrorCrypto,
  'syncErrorStorage' => l10n.syncErrorStorage,
  'syncErrorNotRunning' => l10n.syncErrorNotRunning,
  'syncErrorNotTrusted' => l10n.syncErrorNotTrusted,
  'syncErrorPairingExpired' => l10n.syncErrorPairingExpired,
  'syncErrorPairingRejected' => l10n.syncErrorPairingRejected,
  'syncErrorPairingBusy' => l10n.syncErrorPairingBusy,
  'syncErrorSasMismatch' => l10n.syncErrorSasMismatch,
  'syncErrorNoSession' => l10n.syncErrorNoSession,
  'syncErrorBusy' => l10n.syncErrorBusy,
  'syncErrorTooLarge' => l10n.syncErrorTooLarge,
  'syncErrorInterrupted' => l10n.syncErrorInterrupted,
  'syncResultOk' => l10n.syncResultOk,
  'syncResultConflicts' => l10n.syncResultConflicts,
  'syncResultStubOk' => l10n.syncResultStubOk,
  'syncResultCancelled' => l10n.syncResultCancelled,
  'syncResultNoPairedDevices' => l10n.syncResultNoPairedDevices,
  'syncPairedOk' => l10n.syncPairedOk,
  'syncDeviceForgotten' => l10n.syncDeviceForgotten,
  'syncRestarted' => l10n.syncRestarted,
  'syncQrKeyMismatch' => l10n.syncQrKeyMismatch,
  'syncQrFingerprintMismatch' => l10n.syncQrFingerprintMismatch,
  _ => l10n.syncErrorUnknown,
};

String historyActionLabel(AppLocalizations l10n, HistoryAction action) =>
    switch (action) {
      HistoryAction.updated => l10n.historyActionUpdated,
      HistoryAction.deleted => l10n.historyActionDeleted,
      HistoryAction.conflict => l10n.historyActionConflict,
      HistoryAction.addedBySync => l10n.historyActionAddedBySync,
      HistoryAction.updatedBySync => l10n.historyActionUpdatedBySync,
      HistoryAction.deletedBySync => l10n.historyActionDeletedBySync,
    };
