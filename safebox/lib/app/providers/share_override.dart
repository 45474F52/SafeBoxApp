import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/data/repositories/share_repository_impl.dart';
import 'package:safebox/data/share/share_service.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/share_repository.dart';

final shareOverride = shareRepositoryProvider.overrideWith(
  (ref) => ShareRepositoryImpl(
    passwords: ref.watch(passwordsRepositoryProvider),
    cards: ref.watch(cardsRepositoryProvider),
    notes: ref.watch(notesRepositoryProvider),
    identities: ref.watch(identitiesRepositoryProvider),
    otp: ref.watch(otpRepositoryProvider),
    shareService: ShareService(
      cipher: ref.watch(vaultCipherProvider),
      random: ref.watch(randomServiceProvider),
    ),
    random: ref.watch(randomServiceProvider),
  ),
);
