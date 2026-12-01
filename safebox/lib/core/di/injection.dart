// import 'package:get_it/get_it.dart';
// import 'package:safebox/domain/repositories/bank_cards_repository.dart';
// import 'package:safebox/domain/repositories/passwords_repository.dart';
// import 'package:safebox/domain/repositories/otp_repository.dart';
// import 'package:safebox/domain/usecases/add_or_update_password.dart';
// import 'package:safebox/domain/usecases/get_active_passwords.dart';
// import 'package:safebox/presentation/features/bank_cards/bloc/bank_cards_bloc.dart';
// import 'package:safebox/presentation/features/passwords/bloc/passwords_bloc.dart';
// import 'package:safebox/presentation/features/otp/bloc/otp_bloc.dart';
// import 'package:safebox/data/repositories/otp_repository.dart';

// final getIt = GetIt.instance;

// Future<void> configureDependencies() async {
//   getIt.registerFactory(
//     () => AddOrUpdatePassword(getIt<PasswordsRepository>()),
//   );
//   getIt.registerFactory(() => GetActivePasswords(getIt<PasswordsRepository>()));
//   getIt.registerFactory(
//     () => PasswordsBloc(repository: getIt<PasswordsRepository>()),
//   );
//   getIt.registerFactory(
//     () => BankCardsBloc(repository: getIt<BankCardsRepository>()),
//   );
//   getIt.registerLazySingleton<OtpRepository>(() => OtpRepositoryImpl());
//   getIt.registerFactory(() => OtpBloc(repository: getIt<OtpRepository>()));
// }
