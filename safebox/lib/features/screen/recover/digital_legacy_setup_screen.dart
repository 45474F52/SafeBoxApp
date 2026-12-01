import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/features/screen/recover/emergency_shares_screen.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/recover/shamir_secret_sharing.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';
import 'package:safebox/presentation/common/widgets/app_card.dart';

class DigitalLegacySetupScreen extends StatefulWidget {
  final encrypt.Key masterKey;
  const DigitalLegacySetupScreen({super.key, required this.masterKey});

  @override
  State<DigitalLegacySetupScreen> createState() =>
      _DigitalLegacySetupScreenState();
}

class _DigitalLegacySetupScreenState extends State<DigitalLegacySetupScreen> {
  static const int _minInactivityDays = 7;
  static const int _maxInactivityDays = 90;
  int _totalShares = 5;
  int _threshold = 3;
  bool _isGenerating = false;
  late final TextEditingController _daysController;
  int _inactivityDays = 30;
  final bool _enableCodeRecovery = true;

  int get maxThreshold => _totalShares;
  int get minThreshold => 2;

  @override
  void initState() {
    super.initState();
    _daysController = TextEditingController(text: _inactivityDays.toString());
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.digitalLegacy)),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEmergencyAccessSection(strings),
                const SizedBox(height: AppSpacing.xxl),
                const Divider(thickness: 1.0),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    strings.shamirSettings,
                    style: AppTextStyles.heading2,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildSharesSlider(strings),
                const SizedBox(height: AppSpacing.xxl),
                _buildThresholdSlider(strings),
                const SizedBox(height: AppSpacing.lg),
                _buildExplanation(strings),
                const SizedBox(height: AppSpacing.xxl),
                _buildGenerateButton(strings),
                const SizedBox(height: AppSpacing.lg),
                _buildWarning(strings),
              ],
            ),
          ),
          if (_isGenerating)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      strings.generatingEmergencyShares,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmergencyAccessSection(AppLocalizations strings) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            children: [
              Icon(Icons.family_restroom, color: context.colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                strings.emergencyAccessSetup,
                style: AppTextStyles.heading2.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(strings.inactivityPeriod, style: AppTextStyles.label),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Slider(
                  value: _inactivityDays.toDouble(),
                  min: 7.0,
                  max: 90.0,
                  divisions: 90,
                  label: '$_inactivityDays ${strings.days}',
                  onChanged: (value) {
                    setState(() {
                      _inactivityDays = value.toInt();
                      _daysController.text = _inactivityDays.toString();
                    });
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: _daysController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    labelText: strings.days,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  onSubmitted: (value) {
                    if (value.isEmpty) return;
                    int? intValue = int.tryParse(value);
                    if (intValue != null) {
                      if (intValue < _minInactivityDays) {
                        _daysController.text = _minInactivityDays.toString();
                      } else if (intValue > _maxInactivityDays) {
                        _daysController.text = _maxInactivityDays.toString();
                      }
                      setState(() {
                        _inactivityDays = int.parse(_daysController.text);
                      });
                    }
                  },
                  onChanged: (value) {
                    final days = int.tryParse(value);
                    if (days != null &&
                        days >= _minInactivityDays &&
                        days <= _maxInactivityDays) {
                      setState(() {
                        _inactivityDays = days;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          Text(
            strings.inactivityPeriodDescription,
            style: AppTextStyles.caption.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: AppIconSize.lg,
                  color: context.colors.textOnErrorContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    strings.emergencyAccessDescription,
                    style: AppTextStyles.caption.copyWith(
                      color: context.colors.textOnErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSharesSlider(AppLocalizations strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.numberOfShares, style: AppTextStyles.heading2),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _totalShares.toDouble(),
                min: 3.0,
                max: 9.0,
                divisions: 6,
                label: strings.sharesCountLabel(_totalShares),
                onChanged: (value) {
                  setState(() {
                    _totalShares = value.toInt();
                    if (_threshold > _totalShares) {
                      _threshold = (_totalShares / 2).ceil();
                    }
                  });
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '$_totalShares',
                style: AppTextStyles.heading2.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        Text(
          strings.sharesCountSetting,
          style: AppTextStyles.caption.copyWith(
            color: context.colors.textDisabled,
          ),
        ),
      ],
    );
  }

  Widget _buildThresholdSlider(AppLocalizations strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.thresholdTitle, style: AppTextStyles.heading2),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _threshold.toDouble(),
                min: minThreshold.toDouble(),
                max: maxThreshold.toDouble(),
                divisions: maxThreshold - minThreshold,
                label: strings.sharesCountLabel(_threshold),
                onChanged: (value) {
                  setState(() {
                    _threshold = value.toInt();
                  });
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '$_threshold',
                style: AppTextStyles.heading2.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExplanation(AppLocalizations strings) {
    final securityLevel = _threshold > _totalShares / 2
        ? strings.securityLevelHigh
        : strings.securityLevelMedium;
    final securityColor = _threshold > _totalShares / 2
        ? Colors.green
        : Colors.orange;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        children: [
          Wrap(
            children: [
              Icon(Icons.security, color: securityColor),
              const SizedBox(width: AppSpacing.sm),
              Text(
                strings.securityLevelInfo(securityLevel),
                style: AppTextStyles.label.copyWith(
                  fontWeight: FontWeight.bold,
                  color: securityColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(_getExplanationText(strings), style: AppTextStyles.body),
        ],
      ),
    );
  }

  String _getExplanationText(AppLocalizations strings) {
    final lost = _totalShares - _threshold;
    return '${strings.sharesCountExplanationFirst(_threshold, _totalShares, lost)}'
        '${strings.sharesCountExplanationSecond(_threshold)}';
  }

  Widget _buildGenerateButton(AppLocalizations strings) {
    return SizedBox(
      width: double.infinity,
      height: 64.0,
      child: ElevatedButton.icon(
        onPressed: () => _generateShares(strings),
        icon: Icon(Icons.qr_code, color: context.colors.iconOnPrimary),
        label: Text(
          strings.generateEmergencyQRs,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.textOnPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }

  Widget _buildWarning(AppLocalizations strings) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: context.colors.iconError),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              strings.emergencyQRsExplanation(_threshold),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.textOnErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateShares(AppLocalizations strings) async {
    setState(() {
      _isGenerating = true;
    });
    try {
      if (_enableCodeRecovery) {
        await DigitalLegacyService.setup(
          inactivityDays: _inactivityDays,
          totalShares: _totalShares,
          threshold: _threshold,
        );
      }
      final shamir = ShamirSecretSharing(
        threshold: _threshold,
        totalShares: _totalShares,
      );
      final service = DigitalLegacyService(
        shamir: shamir,
        totalShares: _totalShares,
        threshold: _threshold,
      );
      if (mounted) {
        await service.setupFiles(context, widget.masterKey);
      }
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EmergencySharesScreen(service: service),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        SnackBarProvider.showError(context, e);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }
}
