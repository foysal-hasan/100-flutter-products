import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class OptionGroupsPage extends StatelessWidget {
  const OptionGroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isManager = context.role.isManager;
    final items = context.watch<CollectionCubit<Item>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Options')),
      floatingActionButton: isManager
          ? FloatingActionButton.extended(
              heroTag: 'new_group',
              onPressed: () => context.push<void>(const OptionGroupFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Group'),
            )
          : null,
      body: CollectionView<OptionGroup>(
        empty: const EmptyState(
          icon: Icons.tune_rounded,
          title: 'No options yet',
          message: 'Sizes, milk or extras for your items.',
        ),
        builder: (context, groups) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            for (final g in groups)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  onTap: isManager
                      ? () => context.push<void>(OptionGroupFormPage(group: g))
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              g.name,
                              style: context.text.titleMedium,
                            ),
                          ),
                          Muted(g.isSingle ? 'Choose one' : 'Any number'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final o in g.options)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Expanded(child: Text(o.name)),
                              Text(
                                o.priceCents == 0
                                    ? 'Free'
                                    : '+${context.money(o.priceCents)}',
                                style: context.text.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      Muted(
                        'Used by ${plural(items.where((i) => i.groupIds.contains(g.id)).length, 'item')}',
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class OptionGroupFormPage extends StatefulWidget {
  const OptionGroupFormPage({super.key, this.group});

  final OptionGroup? group;

  @override
  State<OptionGroupFormPage> createState() => _OptionGroupFormPageState();
}

class _OptionGroupFormPageState extends State<OptionGroupFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.group?.name);
  late var _single = widget.group?.isSingle ?? true;
  late final _rows = [
    for (final o in widget.group?.options ?? const [ItemOption('')])
      (
        TextEditingController(text: o.name),
        TextEditingController(text: (o.priceCents / 100).toStringAsFixed(2)),
      ),
  ];

  @override
  void dispose() {
    _name.dispose();
    for (final (name, price) in _rows) {
      name.dispose();
      price.dispose();
    }
    super.dispose();
  }

  void _addRow() => setState(
    () => _rows.add((
      TextEditingController(),
      TextEditingController(text: '0.00'),
    )),
  );

  void _removeRow(int index) {
    final (name, price) = _rows[index];
    setState(() => _rows.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      name.dispose();
      price.dispose();
    });
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<OptionGroup>>();
    final group = OptionGroup(
      id: widget.group?.id ?? newId(),
      name: _name.text.trim(),
      isSingle: _single,
      options: [
        for (final (name, price) in _rows)
          ItemOption(
            name.text.trim(),
            (double.parse(price.text.replaceAll(',', '')) * 100).round(),
          ),
      ],
    );
    widget.group == null ? cubit.add(group) : cubit.update(group);
    ShopDesk.of(context).log('Items', 'Saved the options "${group.name}"');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.group == null ? 'New options' : 'Edit options',
    formKey: _form,
    submitLabel: 'Save options',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name', hintText: 'Size'),
        validator: Validators.required,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Exactly one choice'),
        subtitle: const Text('The first option is preselected'),
        value: _single,
        onChanged: (v) => setState(() => _single = v),
      ),
      for (final (i, (name, price)) in _rows.indexed)
        Row(
          key: ObjectKey(name),
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: 'Option ${i + 1}'),
                validator: Validators.required,
              ),
            ),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Extra'),
                validator: Validators.number(min: 0, max: 1000),
              ),
            ),
            IconButton(
              tooltip: 'Remove option ${i + 1}',
              onPressed: _rows.length == 1 ? null : () => _removeRow(i),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      OutlinedButton.icon(
        onPressed: _addRow,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add option'),
      ),
    ],
  );
}
