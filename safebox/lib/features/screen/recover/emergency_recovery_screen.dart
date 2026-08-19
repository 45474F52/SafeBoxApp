import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/core/utils/app_files_helper.dart';
import 'package:safebox/core/utils/path_helper.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/recover/shamir_secret_sharing.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';

final class EmergencyRecoveryScreen extends StatefulWidget {
  final Function(encrypt.Key) onRecovered;

  const EmergencyRecoveryScreen({super.key, required this.onRecovered});

  @override
  State<EmergencyRecoveryScreen> createState() =>
      _EmergencyRecoveryScreenState();
}

class _EmergencyRecoveryScreenState extends State<EmergencyRecoveryScreen> {
  final List<String> _loadedShares = [];
  final _scannerController = PlatformExtensions.isMobile
      ? MobileScannerController()
      : null;
  int? _threshold;
  bool _isLoadingConfig = true;
  bool _isConfigLoaded = false;

  bool get _canScan => PlatformExtensions.isMobile;
  bool _useScanner = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    if (!_isConfigLoaded) {
      _isConfigLoaded = true;
      _loadConfig();
    }
  }

  Future<void> _loadConfig() async {
    final strings = Strings.of(context);
    final threshold = await _loadThresholdFromConfig(strings);
    setState(() {
      _threshold = threshold;
      _isLoadingConfig = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.recoveryTitle),
        actions: const [],
      ),
      body: _isLoadingConfig
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_canScan)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SegmentedButton<bool>(
                      expandedInsets: const EdgeInsets.symmetric(horizontal: 8.0),
                      segments: [
                        ButtonSegment<bool>(
                          value: true,
                          label: Text(strings.qrScanning),
                          icon: const Icon(Icons.qr_code_scanner),
                        ),
                        ButtonSegment<bool>(
                          value: false,
                          label: Text(strings.loadFile),
                          icon: const Icon(Icons.upload_file),
                        ),
                      ],
                      selected: {_useScanner},
                      onSelectionChanged: (Set<bool> newSelection) {
                        setState(() {
                          _useScanner = newSelection.first;
                        });
                      },
                    ),
                  ),
                if (_threshold != null) ...[
                  LinearProgressIndicator(
                    value: _loadedShares.length / _threshold!,
                    backgroundColor: Colors.grey[300],
                    color: Colors.green,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      strings.sharesLoadingProgress(
                        _loadedShares.length,
                        _threshold ?? 0,
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],

                if (_threshold == null || _loadedShares.length < _threshold!)
                  Expanded(
                    flex: 2,
                    child: _useScanner && _canScan
                        ? _buildScanner(strings)
                        : _buildFileLoader(strings),
                  ),

                if (_loadedShares.isNotEmpty)
                  Expanded(
                    child: Card(
                      margin: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              strings.loadedShares,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: _loadedShares.length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  leading: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                                  title: Text(strings.emergencyShareItem((index + 1))),
                                  subtitle: Text(
                                    _loadedShares[index],
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      setState(() {
                                        _loadedShares.removeAt(index);
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed:
                          _threshold != null &&
                          _loadedShares.length >= (_threshold ?? 0)
                          ? () => _recoverMasterKey(strings)
                          : null,
                      icon: const Icon(Icons.restore),
                      label: Text(strings.restoreWithShares(_loadedShares.length)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildScanner(AppLocalizations strings) {
    return MobileScanner(
      controller: _scannerController,
      onDetect: (capture) => _onScan(strings, capture),
    );
  }

  Widget _buildFileLoader(AppLocalizations strings) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_upload, size: 80, color: Colors.grey),
          const SizedBox(height: 24),
          Text(
            strings.loadShareFile,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            strings.selectShareFile,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => _loadShareFiles(strings),
            icon: const Icon(Icons.file_open),
            label: Text(strings.selectFiles),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          if (_loadedShares.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                strings.totalLoadedShares(_loadedShares.length),
                style: const TextStyle(color: Colors.green),
              ),
            ),
          const SizedBox(height: 16),
          if (_canScan)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _useScanner = true;
                });
              },
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(strings.switchToScanner),
            ),
        ],
      ),
    );
  }

  void _onScan(AppLocalizations strings, BarcodeCapture capture) {
    final code = capture.barcodes.first.rawValue;
    if (code != null && code.isNotEmpty) {
      _addShare(strings, code);
    }
  }

  Future<void> _loadShareFiles(AppLocalizations strings) async {
    try {
      final files = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        dialogTitle: strings.selectShareFiles,
        windowsOptions: WindowsOptions(lockParentWindow: true),
        androidOptions: AndroidOptions(),
        linuxOptions: LinuxOptions(lockParentWindow: true),
      );

      if (files.isNotEmpty) {
        for (final file in files) {
          if (file.path != null) {
            final content = utf8.decode(await file.readAsBytes());
            final share = content.trim();
            _addShare(strings, share);
          }
        }
      }
    } catch (e) {
      _showError(strings.faildToLoadFileError('$e'));
    }
  }

  Future<int?> _loadThresholdFromConfig(AppLocalizations strings) async {
    try {
      final configDir = PathHelper.combineAll(['DigitalLegacy', 'config.json']);
      final configFile = await AppFilesHelper.initializeFile(configDir);

      if (await configFile.exists()) {
        final data = await configFile.readAsString();
        if (data.isEmpty) return null;
        final json = jsonDecode(data);
        return json['threshold'];
      }
    } catch (e) {
      AppLogger.error(strings.fileNotFoundOrReadError(e));
    }
    return null;
  }

  void _addShare(AppLocalizations strings, String share) {
    if (!share.contains(':') || share.split(':').length != 2) {
      _showError(strings.invalidShareFormat);
      return;
    }

    if (_loadedShares.contains(share)) {
      _showError(strings.shareHasBeenLoaded);
      return;
    }

    if (_threshold == null && _loadedShares.isEmpty) {
      if (_threshold == null) {
        _showThresholdDialog();
        return;
      }
    }

    setState(() {
      _loadedShares.add(share);
    });

    _showSuccess(strings.shareLoaded(_loadedShares.length));

    if (_useScanner && _scannerController != null) {
      _scannerController.stop();
      Future.delayed(const Duration(seconds: 1), () {
        if (_threshold == null || _loadedShares.length < _threshold!) {
          _scannerController.start();
        }
      });
    }
  }

  void _showThresholdDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final strings = Strings.of(context);
        int selectedThreshold = 3;
        
        return AlertDialog(
          title: Text(strings.recoverySetttings),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(strings.howManySharesNeeded),
              const SizedBox(height: 16),
              DropdownButton<int>(
                value: selectedThreshold,
                items: [2, 3, 4, 5].map((value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(strings.sharesValue(value)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    selectedThreshold = value;
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _threshold = selectedThreshold;
                });
                Navigator.pop(context);
              },
              child: Text(strings.apply),
            ),
          ],
        );
      },
    );
  }

  Future<void> _recoverMasterKey(AppLocalizations strings) async {
    final shamir = ShamirSecretSharing(
      threshold: _threshold!,
      totalShares: _loadedShares.length,
    );

    final service = DigitalLegacyService(
      shamir: shamir,
      totalShares: _loadedShares.length,
      threshold: _threshold!,
    );

    final key = service.recoverFromFiles(_loadedShares);

    if (key != null && mounted) {
      widget.onRecovered(key);
      if (mounted) {
        Navigator.pop(context);
      }
    } else {
      _showError(strings.restoreFromSharesFailed);
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }
}