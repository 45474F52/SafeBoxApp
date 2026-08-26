import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/shared/custom_controls/tags_input.dart';
import 'package:safebox/domain/vault/entities/password_item.dart';
import 'package:safebox/shared/custom_controls/password_form_field.dart';

class EditPasswordScreen extends StatefulWidget {
  final PasswordItem? item;

  const EditPasswordScreen({super.key, this.item});

  @override
  State<EditPasswordScreen> createState() => _EditPasswordScreenState();
}

class _EditPasswordScreenState extends State<EditPasswordScreen> {
  late final _strings = Strings.of(context);
  late PasswordItem _item;
  late TextEditingController _passwordCtrl;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _item = widget.item ?? PasswordItem.nullObject();
    _passwordCtrl = TextEditingController(text: _item.password);
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate();

    if (isValid == true) {
      _formKey.currentState!.save();
      _save();
    }
  }

  void _save() {
    Navigator.pop(
      context,
      PasswordItem(
        id: widget.item?.id,
        login: _item.login,
        password: _passwordCtrl.text,
        url: _item.url,
        description: _item.description,
        tags: _item.tags,
        pinned: _item.pinState,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(widget.item == null ? _strings.add : _strings.edit),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: _item.url,
                onSaved: (url) => _item = _item.copyWith(url: url),
                decoration: const InputDecoration(
                  labelText: 'URL',
                  prefixIcon: Icon(Icons.link),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: _item.login,
                onSaved: (login) => _item = _item.copyWith(login: login),
                decoration: InputDecoration(
                  labelText: _strings.login,
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return _strings.loginIsRequiredError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              PasswordFormField(controller: _passwordCtrl, useIcon: true),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: _item.description,
                onSaved: (value) => _item = _item.copyWith(description: value),
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  labelText: _strings.description,
                  prefixIcon: const Icon(Icons.info_outline),
                ),
                maxLines: 2,
                minLines: 1,
              ),
              const SizedBox(height: 16.0),
              TagsInput(
                item: _item,
                onUpdate: <T>(item) => setState(() => _item = item),
              ),
              const SizedBox(height: 8.0),
              Text(
                'Last update: ${DateFormat('d MMM yyyy').format(_item.lastUpdate)}', // TODO: translate
                style: TextStyle(
                  fontSize: 11.0,
                  color: context.colors.textDisabled,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10.0,
                children: [
                  ElevatedButton(
                    onPressed: _submit,
                    child: Text(_strings.save),
                  ),
                  ElevatedButton(
                    onPressed: Navigator.of(context).pop,
                    child: Text(_strings.close),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
