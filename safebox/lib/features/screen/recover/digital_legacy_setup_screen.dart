import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/features/screen/recover/emergency_shares_screen.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/recover/shamir_secret_sharing.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';

class DigitalLegacySetupScreen extends StatefulWidget {
  final encrypt.Key masterKey;

  const DigitalLegacySetupScreen({super.key, required this.masterKey});

  @override
  State<DigitalLegacySetupScreen> createState() =>
      _DigitalLegacySetupScreenState();
}

class _DigitalLegacySetupScreenState extends State<DigitalLegacySetupScreen> {
  int _totalShares = 5;
  int _threshold = 3;
  bool _isGenerating = false;
  
  late final TextEditingController _daysController;
  final _trustedPersonController = TextEditingController();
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
    _trustedPersonController.dispose();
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Настройка экстренного доступа
                _buildEmergencyAccessSection(strings),
                const SizedBox(height: 24),

                // Разделитель
                const Divider(thickness: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    strings.shamirSettings,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),

                // Настройка количества частей
                _buildSharesSlider(strings),
                const SizedBox(height: 24),

                // Настройка порога
                _buildThresholdSlider(strings),
                const SizedBox(height: 16),

                // Пояснение
                _buildExplanation(strings),
                const SizedBox(height: 24),

                // Кнопка генерации
                _buildGenerateButton(strings),

                const SizedBox(height: 16),

                // Предупреждение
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
                    const SizedBox(height: 16),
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
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              children: [
                Icon(Icons.family_restroom, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  strings.emergencyAccessSetup,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Имя доверенного лица
            TextField(
              controller: _trustedPersonController,
              decoration: InputDecoration(
                labelText: strings.trustedPersonName,
                hintText: strings.trustedPersonNameHint,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(Icons.person, color: Colors.blue[700]),
              ),
            ),
            const SizedBox(height: 12),

            // Количество дней неактивности
            Text(
              strings.inactivityPeriod,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                // Slider
                Expanded(
                  flex: 3,
                  child: Slider(
                    value: _inactivityDays.toDouble(),
                    min: 7,
                    max: 90,
                    divisions: 83,
                    label: '$_inactivityDays ${strings.days}',
                    onChanged: (value) {
                      setState(() {
                        _inactivityDays = value.toInt();
                        _daysController.text = _inactivityDays.toString();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // Ручной ввод
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _daysController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: strings.days,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: (value) {
                      final days = int.tryParse(value);
                      if (days != null && days >= 7 && days <= 90) {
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
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),

            // Информация
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 22, color: Colors.red[200]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      strings.emergencyAccessDescription,
                      style: TextStyle(fontSize: 12, color: Colors.red[200]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSharesSlider(AppLocalizations strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.numberOfShares,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _totalShares.toDouble(),
                min: 3,
                max: 9,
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$_totalShares',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        Text(
          strings.sharesCountSetting,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildThresholdSlider(AppLocalizations strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.thresholdTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$_threshold',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Wrap(
            children: [
              Icon(Icons.security, color: securityColor),
              const SizedBox(width: 8),
              Text(
                strings.securityLevelInfo(securityLevel),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: securityColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getExplanationText(strings),
            style: const TextStyle(fontSize: 13),
          ),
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
      height: 54,
      child: ElevatedButton.icon(
        onPressed: () => _generateShares(strings),
        icon: const Icon(Icons.qr_code),
        label: Text(
          strings.generateEmergencyQRs,
          style: const TextStyle(fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildWarning(AppLocalizations strings) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[900]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              strings.emergencyQRsExplanation(_threshold),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateShares(AppLocalizations strings) async {
    if (_trustedPersonController.text.trim().isEmpty) {
      SnackBarProvider.showError(context, strings.enterTrustedPersonName);
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      if (_enableCodeRecovery) {
        await DigitalLegacyService.setup(
          trustedInfo: _trustedPersonController.text.trim(),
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