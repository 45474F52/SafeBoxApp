import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/export_import/recovery_kit_pdf_writer.dart';

/// PDF Recovery Kit: заголовок, инструкция, мнемоника (моноширинно),
/// SSS-фрагменты с QR, предупреждение на каждой странице.
///
/// Шрифты: секреты — встроенный Courier (BIP39/shares = ASCII).
/// Локализованный текст — системный TTF с кириллицей (Roboto/Arial/DejaVu).
final class RecoveryKitPdfWriterImpl implements RecoveryKitPdfWriter {
  const RecoveryKitPdfWriterImpl();

  static const _kitVersion = '1';

  @override
  Future<Uint8List> write({
    Sensitive<String>? mnemonic,
    required List<Sensitive<String>> shares,
    required int threshold,
    required int total,
    required String deviceName,
    required DateTime createdAt,
    required RecoveryKitPdfL10n l10n,
  }) async {
    final regular = await _loadSystemFont(_regularFontPaths());
    if (regular == null) {
      throw VaultException('recovery_kit_pdf_font_unavailable');
    }
    final bold = await _loadSystemFont(_boldFontPaths()) ?? regular;
    final mono = pw.Font.courier();
    final theme = pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      italic: regular,
      boldItalic: bold,
    );

    final title = l10n('recoveryKitPdfTitle');
    final warning = l10n('recoveryKitPdfWarning');
    final date = DateFormat('dd.MM.yyyy HH:mm').format(createdAt.toLocal());
    final words =
        mnemonic?.value.trim().split(RegExp(r'\s+')) ?? const <String>[];

    final doc = pw.Document(
      title: title,
      author: 'SafeBox',
      creator: 'SafeBox',
      theme: theme,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 36),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Text(
                  title,
                  style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
              ),
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            warning,
            style: pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            '${l10n('recoveryKitPdfDevice', {'device': deviceName})}'
            '   •   ${l10n('recoveryKitPdfDate', {'date': date})}'
            '   •   ${l10n('recoveryKitPdfVersion', {'version': _kitVersion})}',
            style: pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.red700),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(
              warning,
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            l10n('recoveryKitPdfInstructionsTitle'),
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (words.isNotEmpty) ...[
            pw.Text(
              l10n('recoveryKitPdfMnemonicInstruction'),
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2),
            ),
            pw.SizedBox(height: 4),
          ],
          if (shares.isNotEmpty)
            pw.Text(
              l10n('recoveryKitPdfSssInstruction', {
                'threshold': threshold,
                'total': total,
              }),
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2),
            ),
          pw.SizedBox(height: 18),
          if (words.isNotEmpty) ...[
            pw.Text(
              l10n('recoveryKitPdfMnemonicTitle', {'count': words.length}),
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < words.length; i++)
                  pw.Container(
                    width: 150,
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                    ),
                    child: pw.Text(
                      '${i + 1}. ${words[i]}',
                      style: pw.TextStyle(font: mono, fontSize: 12),
                    ),
                  ),
              ],
            ),
            pw.SizedBox(height: 18),
          ],
          if (shares.isNotEmpty) ...[
            pw.Text(
              l10n('recoveryKitPdfSharesTitle', {
                'total': total,
                'threshold': threshold,
              }),
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              l10n('recoveryKitPdfScanHint'),
              style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 10),
            for (var i = 0; i < shares.length; i++)
              _shareBlock(
                l10n: l10n,
                index: i,
                total: total,
                value: shares[i].value,
                mono: mono,
              ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _shareBlock({
    required RecoveryKitPdfL10n l10n,
    required int index,
    required int total,
    required String value,
    required pw.Font mono,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  l10n('recoveryKitPdfShareLabel', {
                    'index': index + 1,
                    'total': total,
                  }),
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(value, style: pw.TextStyle(font: mono, fontSize: 8.5)),
              ],
            ),
          ),
          pw.SizedBox(width: 12),
          pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: value,
            width: 110,
            height: 110,
            drawText: false,
          ),
        ],
      ),
    );
  }

  // ── Системные шрифты с кириллицей ─────────────────────────────────────────

  List<String> _regularFontPaths() {
    if (Platform.isAndroid) {
      return const ['/system/fonts/Roboto-Regular.ttf'];
    }
    if (Platform.isWindows) {
      final win = Platform.environment['WINDIR'] ?? r'C:\Windows';
      return ['$win\\Fonts\\arial.ttf', '$win\\Fonts\\segoeui.ttf'];
    }
    return const [
      '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
      '/usr/share/fonts/dejavu/DejaVuSans.ttf',
      '/usr/share/fonts/dejavu-sans-fonts/DejaVuSans.ttf',
      '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
      '/usr/share/fonts/liberation-sans/LiberationSans-Regular.ttf',
      '/usr/share/fonts/noto/NotoSans-Regular.ttf',
      '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',
    ];
  }

  List<String> _boldFontPaths() {
    if (Platform.isAndroid) {
      return const ['/system/fonts/Roboto-Bold.ttf'];
    }
    if (Platform.isWindows) {
      final win = Platform.environment['WINDIR'] ?? r'C:\Windows';
      return ['$win\\Fonts\\arialbd.ttf', '$win\\Fonts\\segoeuib.ttf'];
    }
    return const [
      '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
      '/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf',
      '/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf',
      '/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf',
      '/usr/share/fonts/liberation-sans/LiberationSans-Bold.ttf',
      '/usr/share/fonts/noto/NotoSans-Bold.ttf',
      '/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf',
    ];
  }

  Future<pw.Font?> _loadSystemFont(List<String> paths) async {
    for (final path in paths) {
      try {
        final file = File(path);
        if (!await file.exists()) continue;
        final bytes = await file.readAsBytes();
        return pw.Font.ttf(
          ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes),
        );
      } catch (_) {
        // Кандидат не подошёл — пробуем следующий.
      }
    }
    return null;
  }
}
