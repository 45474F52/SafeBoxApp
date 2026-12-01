import 'dart:io';
import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/services/app_values.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';

final class EmergencySharesScreen extends StatelessWidget {
  final DigitalLegacyService service;
  const EmergencySharesScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final files = service.files;
    final strings = Strings.of(context);
    final imageFiles = files.where((f) => f.path.endsWith('.png')).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.sharesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, size: AppIconSize.lg),
            onPressed: PlatformExtensions.isMobile
                ? () => _shareAll(context, strings)
                : null,
            tooltip: strings.shareQRs,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle,
                  color: context.colors.success,
                  size: AppIconSize.xl * 1.5,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  strings.generatedQrCodes(imageFiles.length),
                  style: AppTextStyles.heading2,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  strings.neededSharesCount(service.shamir.threshold),
                  style: AppTextStyles.label,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: imageFiles.length,
              itemBuilder: (context, index) {
                return _buildShareCard(
                  context,
                  strings,
                  index,
                  imageFiles[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareCard(
    BuildContext context,
    AppLocalizations strings,
    int index,
    File file,
  ) {
    final isNarrowScreen =
        MediaQuery.widthOf(context) <= ScreenSize.tablet.minWidth;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.md),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: context.colors.primary,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(color: context.colors.textOnPrimary),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.emergencyShareItem((index + 1)),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _getSuggestion(strings, index),
                        style: AppTextStyles.caption.copyWith(
                          color: context.colors.textDisabled,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Image.file(file, height: 200.0, width: 200.0),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: isNarrowScreen
                      ? IconButton(
                          icon: const Icon(Icons.share, size: AppIconSize.lg),
                          onPressed: PlatformExtensions.isMobile
                              ? () =>
                                    _shareSingle(context, strings, index, file)
                              : null,
                        )
                      : OutlinedButton.icon(
                          onPressed: PlatformExtensions.isMobile
                              ? () =>
                                    _shareSingle(context, strings, index, file)
                              : null,
                          icon: const Icon(Icons.share, size: AppIconSize.md),
                          label: Text(strings.share),
                        ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: isNarrowScreen
                      ? IconButton(
                          icon: const Icon(
                            Icons.save_alt,
                            size: AppIconSize.lg,
                          ),
                          onPressed: () => _saveToGalleryInfo(context, strings),
                        )
                      : OutlinedButton.icon(
                          onPressed: () => _saveToGalleryInfo(context, strings),
                          icon: const Icon(
                            Icons.save_alt,
                            size: AppIconSize.md,
                          ),
                          label: Text(strings.save),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getSuggestion(AppLocalizations strings, int index) {
    final suggestions = strings.shareSuggestions.split(', ');
    if (index < suggestions.length) {
      return suggestions[index];
    }
    return strings.storeInSecureLocation((index + 1));
  }

  Future<void> _shareSingle(
    BuildContext context,
    AppLocalizations strings,
    int index,
    File file,
  ) async {
    final params = ShareParams(
      title: strings.emergencyShareTitle((index + 1)),
      text: strings.emergencyShareDescription((index + 1)),
      files: [XFile(file.path)],
    );
    await SharePlus.instance.share(params);
  }

  Future<void> _shareAll(BuildContext context, AppLocalizations strings) async {
    final files = service.files.map((f) => XFile(f.path)).toList();
    final params = ShareParams(
      title: strings.emergencySharesTitle,
      text: strings.emergencySharesDescription(
        files.length,
        service.shamir.threshold,
      ),
      files: files,
    );
    await SharePlus.instance.share(params);
  }

  Future<void> _saveToGalleryInfo(
    BuildContext context,
    AppLocalizations strings,
  ) async {
    SnackBarProvider.showSuccess(context, strings.qrSaved);
  }
}
