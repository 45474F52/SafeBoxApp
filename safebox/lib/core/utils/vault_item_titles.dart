import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_item.dart';

abstract final class VaultItemTitles {
  static String titleOf(VaultItem item) {
    switch (item) {
      case PasswordItem():
        return item.title.isNotEmpty
            ? item.title
            : (item.login.isNotEmpty ? item.login : item.id);
      case BankCard():
        return item.bank.isNotEmpty
            ? item.bank
            : (item.holderName.isNotEmpty ? item.holderName : item.id);
      case SecureNote():
        return item.title.isNotEmpty ? item.title : item.id;
      case Identity():
        final name = [
          item.lastName,
          item.firstName,
          item.middleName,
        ].where((s) => s.isNotEmpty).join(' ');
        return name.isNotEmpty ? name : item.id;
      case OtpAccount():
        return item.issuer.isNotEmpty
            ? item.issuer
            : (item.account.isNotEmpty ? item.account : item.id);
      default:
        throw UnimplementedError(
          'not implemented titleOf for ${item.runtimeType}',
        );
    }
  }
}
