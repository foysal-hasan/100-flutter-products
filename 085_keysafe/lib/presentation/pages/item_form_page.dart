import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../../domain/one_time_code.dart';
import '../../domain/password.dart';
import '../cubits/vault_controller.dart';
import '../widgets/vault_widgets.dart';

/// Creates or edits an item. The fields come from its kind.
class ItemFormPage extends StatefulWidget {
  const ItemFormPage({
    super.key,
    required this.kind,
    this.item,
    this.password,
    this.folderId,
  });

  final ItemKind kind;
  final VaultItem? item;

  /// Prefills a generated password.
  final String? password;
  final String? folderId;

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _fields = {
    for (final field in widget.kind.fields)
      field: TextEditingController(
        text:
            widget.item?.fields[field] ??
            (field == FieldKey.password ? widget.password : null),
      ),
  };
  late String? _folderId = widget.item?.folderId ?? widget.folderId;

  @override
  void dispose() {
    _title.dispose();
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validate(FieldKey field, String text) {
    if (field == FieldKey.otpSecret &&
        text.trim().isNotEmpty &&
        parseSetupKey(text) == null) {
      return 'Paste the setup key or the otpauth link';
    }
    return fieldError(
      field,
      text,
      isRequired: widget.kind.required.contains(field),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final now = DateTime.now();
    final fields = {
      for (final MapEntry(:key, :value) in _fields.entries)
        if (value.text.trim().isNotEmpty)
          key: switch (key) {
            FieldKey.otpSecret => parseSetupKey(value.text)!,
            // Spaces can be part of a password.
            FieldKey.password => value.text,
            _ => value.text.trim(),
          },
    };
    final controller = VaultController.of(context);
    final item = widget.item;
    if (item == null) {
      controller.create(
        VaultItem(
          id: newId(),
          title: _title.text.trim(),
          kind: widget.kind,
          fields: fields,
          updatedAt: now,
          passwordChangedAt: now,
          folderId: _folderId,
        ),
      );
    } else {
      controller.save(
        item.edit(
          title: _title.text.trim(),
          fields: fields,
          folderId: _folderId,
          now: now,
        ),
      );
    }
    context
      ..pop<void>()
      ..toast('${_title.text.trim()} saved');
  }

  @override
  Widget build(BuildContext context) {
    final folders = context.watch<CollectionCubit<Folder>>().items;
    final noun = widget.kind.label.toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'New $noun' : 'Edit $noun'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save')),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const DemoNotice(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: Validators.required,
            ),
            for (final field in widget.kind.fields)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _FieldInput(
                  field: field,
                  controller: _fields[field]!,
                  validator: (v) => _validate(field, v ?? ''),
                ),
              ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String?>(
              initialValue: folders.any((f) => f.id == _folderId)
                  ? _folderId
                  : null,
              decoration: const InputDecoration(labelText: 'Folder'),
              items: [
                const DropdownMenuItem(child: Text('No folder')),
                for (final folder in folders)
                  DropdownMenuItem(value: folder.id, child: Text(folder.name)),
              ],
              onChanged: (id) => _folderId = id,
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldInput extends StatefulWidget {
  const _FieldInput({
    required this.field,
    required this.controller,
    required this.validator,
  });

  final FieldKey field;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;

  @override
  State<_FieldInput> createState() => _FieldInputState();
}

class _FieldInputState extends State<_FieldInput> {
  late bool _isHidden = widget.field.isSecret;

  static TextInputType _keyboard(FieldKey field) => switch (field) {
    FieldKey.cardNumber || FieldKey.cvv || FieldKey.pin => TextInputType.number,
    FieldKey.expiry => TextInputType.datetime,
    FieldKey.email => TextInputType.emailAddress,
    FieldKey.phone => TextInputType.phone,
    FieldKey.website => TextInputType.url,
    _ when field.isLong => TextInputType.multiline,
    _ => TextInputType.text,
  };

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final isPassword = field == FieldKey.password;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          obscureText: _isHidden,
          minLines: field.isLong ? 2 : 1,
          maxLines: field.isLong ? 5 : 1,
          autocorrect: field.isLong,
          enableSuggestions: field.isLong,
          keyboardType: _keyboard(field),
          onChanged: isPassword ? (_) => setState(() {}) : null,
          decoration: InputDecoration(
            labelText: isPassword ? 'Sample password' : field.label,
            hintText: field == FieldKey.website ? 'https://' : null,
            suffixIcon: !field.isSecret
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isPassword)
                        IconButton(
                          tooltip: 'Generate password',
                          onPressed: () => setState(() {
                            widget.controller.text = generatePassword(
                              const GeneratorOptions(),
                            );
                            _isHidden = false;
                          }),
                          icon: const Icon(Icons.autorenew_rounded),
                        ),
                      IconButton(
                        tooltip:
                            '${_isHidden ? 'Show' : 'Hide'} ${field.label.toLowerCase()}',
                        onPressed: () => setState(() => _isHidden = !_isHidden),
                        icon: Icon(
                          _isHidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (isPassword) StrengthMeter(widget.controller.text),
      ],
    );
  }
}
