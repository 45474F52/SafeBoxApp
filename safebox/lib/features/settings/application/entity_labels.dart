import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

String entityTypeLabel(AppLocalizations l10n, VaultEntityType type) =>
    switch (type) {
      VaultEntityType.password => l10n.entityTypePassword,
      VaultEntityType.card => l10n.entityTypeCard,
      VaultEntityType.note => l10n.entityTypeNote,
      VaultEntityType.identity => l10n.entityTypeIdentity,
      VaultEntityType.otp => l10n.entityTypeOtp,
    };
