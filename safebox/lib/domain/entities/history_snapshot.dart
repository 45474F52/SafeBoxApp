import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_item.dart';

part 'history_snapshot.freezed.dart';

/// Полный snapshot сущности после действия. Типобезопасно, без JSON.
/// toString entity замаскированы; снаружи ещё Sensitive-обёртка.
@freezed
sealed class HistorySnapshot with _$HistorySnapshot {
  const factory HistorySnapshot.password(PasswordItem item) = PasswordSnapshot;
  const factory HistorySnapshot.card(BankCard item) = CardSnapshot;
  const factory HistorySnapshot.otp(OtpAccount item) = OtpSnapshot;
  const factory HistorySnapshot.note(SecureNote item) = NoteSnapshot;
  const factory HistorySnapshot.identity(Identity item) = IdentitySnapshot;
}
