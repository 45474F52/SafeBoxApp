import 'package:desktop_drop/desktop_drop.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/disabled_widget.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

final class DragDropZone extends StatefulWidget {
  final Set<String> allowedExtensions;
  final void Function(String path)? onFileValidated;

  const DragDropZone({
    super.key,
    this.allowedExtensions = const {'csv'},
    this.onFileValidated,
  });

  @override
  State<StatefulWidget> createState() => _DragDropZoneState();
}

final class _DragDropZoneState extends State<DragDropZone> {
  bool _isDragging = false;
  bool _isPicking = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      children: [
        DisabledWidget(
          text: strings.notAllowedMsg,
          description: strings.selectFileForImport,
          useBottomPadding: false,
          isActive: !_isPicking,
          child: DropTarget(
            enable: !_isPicking,
            onDragEntered: (details) => setState(() => _isDragging = true),
            onDragExited: (details) => setState(() => _isDragging = false),
            onDragDone: (details) {
              setState(() => _isDragging = false);
              if (details.files.isNotEmpty) {
                final file = details.files.first;
                if (_isValidFile(file.path)) {
                  setState(() => _error = null);
                  widget.onFileValidated?.call(file.path);
                } else {
                  setState(
                    () => _error = strings.ivalidFileFormatError(
                      widget.allowedExtensions.join(', '),
                    ),
                  );
                }
              }
            },
            child: InkWell(
              onTap: () => _pickFile(strings),
              borderRadius: BorderRadius.circular(12.0),
              child: DottedBorder(
                options: RectDottedBorderOptions(
                  dashPattern: const [8, 4], // 8 пикселей линия, 4 пробел
                  color: _error != null
                      ? Colors.red
                      : (_isDragging
                            ? Colors.blue
                            : Colors.grey.withAlpha(128)),
                  strokeWidth: 2.0,
                ),
                child: Container(
                  width: double.infinity,
                  height: 160.0,
                  decoration: BoxDecoration(
                    color: _isDragging
                        ? Colors.blue.withAlpha(12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _error != null
                            ? Icons.error_outline
                            : Icons.file_present_rounded,
                        size: 44,
                        color: _error != null
                            ? Colors.red
                            : (_isDragging ? Colors.blue : Colors.grey),
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        strings.dragDropTooltip,
                        style: TextStyle(
                          color: _isDragging ? Colors.blue : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
      ],
    );
  }

  bool _isValidFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return widget.allowedExtensions.contains(ext);
  }

  Future<void> _pickFile(AppLocalizations strings) async {
    if (_isPicking) {
      return;
    }

    setState(() {
      _isPicking = true;
    });

    try {
      final result = await FilePickerPlatform.instance.pickFile(
        dialogTitle: strings.pickFileForImport,
        type: FileType.custom,
        allowedExtensions: widget.allowedExtensions.toList(),
        windowsOptions: WindowsOptions(lockParentWindow: true),
        androidOptions: AndroidOptions(),
        linuxOptions: LinuxOptions(lockParentWindow: true),
      );

      if (result != null && result.path != null) {
        widget.onFileValidated?.call(result.path!);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }
}
