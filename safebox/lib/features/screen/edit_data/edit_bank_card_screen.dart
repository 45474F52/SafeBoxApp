import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/shared/custom_controls/tags_input.dart';
import 'package:safebox/domain/vault/entities/bank_card.dart';

class EditBankCardScreen extends StatefulWidget {
  final BankCard? item;

  const EditBankCardScreen({super.key, this.item});

  @override
  State<StatefulWidget> createState() => _EditBankCardScreenState();
}

class _EditBankCardScreenState extends State<EditBankCardScreen> {
  late final _strings = Strings.of(context);
  late BankCard _item;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _item = widget.item ?? BankCard.nullObject();
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate();

    if (isValid == true) {
      _formKey.currentState!.save();
      _save();
    }
  }

  void _save() {
    final item = BankCard(
      id: widget.item?.id,
      number: _item.number,
      validityPeriod: _item.validityPeriod,
      owner: _item.owner,
      title: _item.title,
      description: _item.description,
      tags: _item.tags,
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(widget.item == null ? _strings.add : _strings.edit),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: _item.number,
                onSaved: (number) => _item = _item.copyWith(number: number),
                decoration: InputDecoration(labelText: _strings.cardNumber),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return _strings.enterValue;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                spacing: 8.0,
                children: [
                  IconButton(
                    icon: Icon(Icons.calendar_month),
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _item.validityPeriod,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2099),
                        initialEntryMode: DatePickerEntryMode.calendarOnly,
                        initialDatePickerMode: DatePickerMode.day,
                      );

                      if (picked != null) {
                        _item = _item.copyWith(validityPeriod: picked);
                        setState(() {});
                      }
                    },
                  ),
                  Expanded(
                    child: InputDatePickerFormField(
                      initialDate: _item.validityPeriod,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2099),
                      onDateSaved: (value) =>
                          _item = _item.copyWith(validityPeriod: value),
                      fieldLabelText: _strings.expirationDate,
                      keyboardType: TextInputType.datetime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: _item.owner,
                onSaved: (owner) => _item = _item.copyWith(owner: owner),
                decoration: InputDecoration(labelText: _strings.ownerName),
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: _item.title,
                onSaved: (title) => _item = _item.copyWith(title: title),
                decoration: InputDecoration(labelText: _strings.cardName),
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: _item.description,
                onSaved: (value) => _item = _item.copyWith(description: value),
                decoration: InputDecoration(
                  labelText: _strings.cardDescription,
                ),
                keyboardType: TextInputType.multiline,
                maxLines: 2,
                minLines: 1,
              ),
              const SizedBox(height: 16.0),
              TagsInput(
                item: _item,
                onUpdate: <T>(item) => setState(() => _item = item),
              ),
              const Spacer(),
              ElevatedButton(onPressed: _submit, child: Text(_strings.save)),
            ],
          ),
        ),
      ),
    );
  }
}
