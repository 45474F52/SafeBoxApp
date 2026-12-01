/// Имена файлов vault: один зашифрованный файл на purpose.
abstract final class VaultFiles {
  static const passwords = 'vault-passwords.enc';
  static const cards = 'vault-cards.enc';
  static const notes = 'vault-notes.enc';
  static const identities = 'vault-identities.enc';
  static const otp = 'vault-otp.enc';
  static const history = 'vault-history.enc';
  static const settings = 'vault-settings.enc';
}
