import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';
import '../../domain/usual.dart';

/// Names a drink to save it, or edits [existing].
class UsualSheet extends StatefulWidget {
  const UsualSheet({
    super.key,
    required this.item,
    required this.config,
    this.existing,
  });

  final MenuItem item;
  final DrinkConfig config;
  final Usual? existing;

  @override
  State<UsualSheet> createState() => _UsualSheetState();
}

class _UsualSheetState extends State<UsualSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.existing?.name ?? 'My ${widget.item.name}',
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final taken = context.read<CollectionCubit<Usual>>().items.any(
      (u) => u.id != widget.existing?.id && u.name.toLowerCase() == name,
    );
    return taken ? 'You already have a usual with this name' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Usual>>();
    final usual = Usual(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      itemId: widget.item.id,
      config: widget.config,
    );
    widget.existing == null ? cubit.add(usual) : cubit.update(usual);
    context
      ..pop<void>()
      ..toast('${usual.name} saved');
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.existing == null ? 'Save as usual' : 'Rename usual',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: Gap.xs),
        Text(
          BagLine(item: widget.item, config: widget.config).summary,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 24,
          validator: _validate,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _save, child: const Text('Save')),
        ),
      ],
    ),
  );
}
