import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

/// М6: единственный маппинг тип→иконка/лейбл.
extension VaultEntityTypeUi on VaultEntityType {
  IconData get icon => switch (this) {
    VaultEntityType.password => Icons.key,
    VaultEntityType.card => Icons.credit_card,
    VaultEntityType.note => Icons.description_outlined,
    VaultEntityType.identity => Icons.person_outline,
    VaultEntityType.otp => Icons.security,
  };

  String label(AppLocalizations l10n) => switch (this) {
    VaultEntityType.password => l10n.vaultTypePassword,
    VaultEntityType.card => l10n.vaultTypeCard,
    VaultEntityType.note => l10n.vaultTypeNote,
    VaultEntityType.identity => l10n.vaultTypeIdentity,
    VaultEntityType.otp => l10n.vaultTypeOtp,
  };
}
