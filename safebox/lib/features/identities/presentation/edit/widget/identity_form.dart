import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/identity_document.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_controller.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_view_state.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';
import 'package:safebox/shared/widgets/tags_field.dart';

class IdentityForm extends ConsumerStatefulWidget {
  const IdentityForm({
    super.key,
    required this.state,
    required this.controller,
  });
  final IdentitiesEditViewState state;
  final IdentitiesEditController controller;

  @override
  ConsumerState<IdentityForm> createState() => _IdentityFormState();
}

class _IdentityFormState extends ConsumerState<IdentityForm> {
  late final TextEditingController _firstNameCtl;
  late final TextEditingController _lastNameCtl;
  late final TextEditingController _middleNameCtl;
  late final TextEditingController _emailCtl;
  late final TextEditingController _phoneCtl;
  late final TextEditingController _streetCtl;
  late final TextEditingController _cityCtl;
  late final TextEditingController _regionCtl;
  late final TextEditingController _postalCtl;
  late final TextEditingController _countryCtl;
  late final TextEditingController _notesCtl;

  @override
  void initState() {
    super.initState();
    final d = widget.state.draft;
    _firstNameCtl = TextEditingController(text: d.firstName);
    _lastNameCtl = TextEditingController(text: d.lastName);
    _middleNameCtl = TextEditingController(text: d.middleName);
    _emailCtl = TextEditingController(text: d.email);
    _phoneCtl = TextEditingController(text: d.phone);
    _streetCtl = TextEditingController(text: d.address.street);
    _cityCtl = TextEditingController(text: d.address.city);
    _regionCtl = TextEditingController(text: d.address.region);
    _postalCtl = TextEditingController(text: d.address.postalCode);
    _countryCtl = TextEditingController(text: d.address.country);
    _notesCtl = TextEditingController(text: d.notes?.value ?? '');
  }

  @override
  void dispose() {
    _firstNameCtl.dispose();
    _lastNameCtl.dispose();
    _middleNameCtl.dispose();
    _emailCtl.dispose();
    _phoneCtl.dispose();
    _streetCtl.dispose();
    _cityCtl.dispose();
    _regionCtl.dispose();
    _postalCtl.dispose();
    _countryCtl.dispose();
    _notesCtl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant IdentityForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final d = widget.state.draft;
    _sync(_firstNameCtl, d.firstName);
    _sync(_lastNameCtl, d.lastName);
    _sync(_middleNameCtl, d.middleName);
    _sync(_emailCtl, d.email);
    _sync(_phoneCtl, d.phone);
    _sync(_streetCtl, d.address.street);
    _sync(_cityCtl, d.address.city);
    _sync(_regionCtl, d.address.region);
    _sync(_postalCtl, d.address.postalCode);
    _sync(_countryCtl, d.address.country);
    _sync(_notesCtl, d.notes?.value ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.state.errors;
    return ListView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        _SectionHeader(title: context.l10n.identitiesSectionPersonal),
        AppTextField(
          controller: _lastNameCtl,
          label: context.l10n.identitiesFieldLastName,
          textInputAction: TextInputAction.next,
          onChanged: (v) {
            widget.controller.setLastName(v);
            widget.controller.clearError(IdentityEditField.lastName);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _firstNameCtl,
          label: context.l10n.identitiesFieldFirstName,
          textInputAction: TextInputAction.next,
          autofocus: widget.state.mode == IdentitiesEditMode.create,
          errorText: errors[IdentityEditField.firstName] != null
              ? context.l10n.validationRequired
              : null,
          onChanged: (v) {
            widget.controller.setFirstName(v);
            widget.controller.clearError(IdentityEditField.firstName);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _middleNameCtl,
          label: context.l10n.identitiesFieldMiddleName,
          textInputAction: TextInputAction.next,
          onChanged: widget.controller.setMiddleName,
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: context.l10n.identitiesSectionContacts),
        AppTextField(
          controller: _emailCtl,
          label: context.l10n.identitiesFieldEmail,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: widget.controller.setEmail,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _phoneCtl,
          label: context.l10n.identitiesFieldPhone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          onChanged: widget.controller.setPhone,
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: context.l10n.identitiesSectionAddress),
        AppTextField(
          controller: _streetCtl,
          label: context.l10n.identitiesFieldStreet,
          textInputAction: TextInputAction.next,
          onChanged: widget.controller.setStreet,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _cityCtl,
                label: context.l10n.identitiesFieldCity,
                textInputAction: TextInputAction.next,
                onChanged: widget.controller.setCity,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppTextField(
                controller: _regionCtl,
                label: context.l10n.identitiesFieldRegion,
                textInputAction: TextInputAction.next,
                onChanged: widget.controller.setRegion,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _postalCtl,
                label: context.l10n.identitiesFieldPostalCode,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                onChanged: widget.controller.setPostalCode,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppTextField(
                controller: _countryCtl,
                label: context.l10n.identitiesFieldCountry,
                onChanged: widget.controller.setCountry,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: context.l10n.identitiesSectionDocuments),
        ...widget.state.draft.documents.asMap().entries.map((entry) {
          return _DocumentRow(
            index: entry.key,
            doc: entry.value,
            onChanged: (updatedDoc) =>
                widget.controller.updateDocument(entry.key, updatedDoc),
            onRemove: () => widget.controller.removeDocument(entry.key),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => widget.controller.addDocument(
            const IdentityDocument(number: Sensitive('')),
          ),
          icon: const Icon(Icons.add),
          label: Text(context.l10n.identitiesAddDocument),
        ),
        const SizedBox(height: 24),
        _SectionHeader(title: context.l10n.identitiesSectionNotes),
        AppTextField(
          controller: _notesCtl,
          label: context.l10n.identitiesFieldNotes,
          maxLines: 4,
          minLines: 2,
          sensitive: true,
          onChanged: (v) => widget.controller.setNotes(Sensitive(v)),
        ),
        const SizedBox(height: 16),
        TagsField(
          tags: widget.state.draft.tags,
          onAdd: widget.controller.addTag,
          onRemove: widget.controller.removeTag,
          addLabel: context.l10n.identitiesFieldTag,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(context.l10n.identitiesFieldFavorite),
          value: widget.state.draft.favorite,
          onChanged: (_) => widget.controller.toggleFavorite(),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  void _sync(TextEditingController ctl, String value) {
    if (ctl.text == value) return;
    ctl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _DocumentRow extends StatefulWidget {
  const _DocumentRow({
    required this.index,
    required this.doc,
    required this.onChanged,
    required this.onRemove,
  });
  final int index;
  final IdentityDocument doc;
  final ValueChanged<IdentityDocument> onChanged;
  final VoidCallback onRemove;

  @override
  State<_DocumentRow> createState() => _DocumentRowState();
}

class _DocumentRowState extends State<_DocumentRow> {
  late final TextEditingController _numberCtl;
  late final TextEditingController _issuedByCtl;

  @override
  void initState() {
    super.initState();
    _numberCtl = TextEditingController(text: widget.doc.number.value);
    _issuedByCtl = TextEditingController(text: widget.doc.issuedBy);
  }

  @override
  void didUpdateWidget(covariant _DocumentRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doc.number.value != widget.doc.number.value) {
      _sync(_numberCtl, widget.doc.number.value);
    }
    if (oldWidget.doc.issuedBy != widget.doc.issuedBy) {
      _sync(_issuedByCtl, widget.doc.issuedBy);
    }
  }

  @override
  void dispose() {
    _numberCtl.dispose();
    _issuedByCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButton<DocumentType>(
                    isExpanded: true,
                    value: widget.doc.type,
                    items: DocumentType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(_typeLabel(t)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        widget.onChanged(widget.doc.copyWith(type: v));
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: context.colors.error),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppSecureField(
              controller: _numberCtl,
              label: context.l10n.identitiesFieldDocNumber,
              onChanged: (v) =>
                  widget.onChanged(widget.doc.copyWith(number: Sensitive(v))),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: _issuedByCtl,
              label: context.l10n.identitiesFieldDocIssuedBy,
              textInputAction: TextInputAction.next,
              onChanged: (v) =>
                  widget.onChanged(widget.doc.copyWith(issuedBy: v)),
            ),
          ],
        ),
      ),
    );
  }

  void _sync(TextEditingController ctl, String value) {
    if (ctl.text == value) return;
    ctl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  String _typeLabel(DocumentType t) {
    switch (t) {
      case DocumentType.passport:
        return context.l10n.docTypePassport;
      case DocumentType.nationalId:
        return context.l10n.docTypeNationalId;
      case DocumentType.driverLicense:
        return context.l10n.docTypeDriverLicense;
      case DocumentType.taxId:
        return context.l10n.docTypeTaxId;
      case DocumentType.insurance:
        return context.l10n.docTypeInsurance;
      case DocumentType.other:
        return context.l10n.docTypeOther;
    }
  }
}
