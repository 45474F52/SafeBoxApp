import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/data/export_import/encrypted_archive_writer_impl.dart';
import 'package:safebox/domain/export_import/encrypted_archive_writer.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/usecases/export_to_encrypted_archive.dart';

final exportToEncryptedArchiveProvider = Provider<ExportToEncryptedArchive>(
  (ref) => ExportToEncryptedArchive(
    writer: ref.watch(encryptedArchiveWriterProvider),
    audit: ref.watch(auditLogRepositoryProvider),
  ),
);

final List<Override> exportArchiveOverrides = [
  encryptedArchiveWriterProvider.overrideWithValue(
    const EncryptedArchiveWriterImpl(),
  ),
];
