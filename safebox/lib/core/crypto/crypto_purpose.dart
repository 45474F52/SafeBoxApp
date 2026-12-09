/// Строковые неймспейсы для VaultCipher.
/// Значение участвует в AAD внутри адаптера: смена строки после создания
/// vault = файл не расшифруется. Константы зафиксированы, не переименовывать.
abstract final class CryptoPurpose {
  static const vaultMasterKey = 'vault-master-key';
  static const vaultMnemonic = 'vault-mnemonic';
  static const String vaultPasswords = 'vault-passwords';
  static const String vaultCards = 'vault-cards';
  static const String vaultNotes = 'vault-notes';
  static const String vaultIdentities = 'vault-identities';
  static const String vaultOtp = 'vault-otp';
  static const String vaultHistory = 'vault-history';
  static const String vaultSettings = 'vault-settings';
  static const String share = 'share';
}
