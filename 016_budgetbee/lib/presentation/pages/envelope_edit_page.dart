import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';

class EnvelopeEditPage extends StatefulWidget {
  const EnvelopeEditPage({super.key, this.existing});

  final Envelope? existing;

  @override
  State<EnvelopeEditPage> createState() => _EnvelopeEditPageState();
}

class _EnvelopeEditPageState extends State<EnvelopeEditPage> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _limit = TextEditingController(
    text: widget.existing?.limit.toStringAsFixed(2),
  );
  late final _goal = TextEditingController(
    text: widget.existing?.goal?.toStringAsFixed(2),
  );
  late String _icon = widget.existing?.icon ?? envelopeIcons.keys.first;
  late int _color = widget.existing?.color ?? envelopeColors.first;
  late EnvelopeGroup _group =
      widget.existing?.group ?? EnvelopeGroup.essentials;
  late bool _rollover = widget.existing?.rollover ?? true;

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    _goal.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim().toLowerCase();
    final taken = context.store<Envelope>().items.any(
      (e) => e.id != widget.existing?.id && e.name.toLowerCase() == name,
    );
    return Validators.required(value) ??
        (taken ? 'You already have this envelope' : null);
  }

  void _save() {
    final cubit = context.store<Envelope>();
    final existing = widget.existing;
    final value = Envelope(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      color: _color,
      limit: MoneyField.parse(_limit.text),
      group: _group,
      rollover: _rollover || _group == EnvelopeGroup.savings,
      archived: existing?.archived ?? false,
      goal: _group == EnvelopeGroup.savings && _goal.text.trim().isNotEmpty
          ? MoneyField.parse(_goal.text)
          : null,
      position:
          existing?.position ??
          cubit.items.fold(0, (m, e) => e.position >= m ? e.position + 1 : m),
    );
    existing == null ? cubit.add(value) : cubit.update(value);
    context.pop();
  }

  Future<void> _archive() async {
    final envelope = widget.existing!;
    final now = DateTime.now();
    final status = context.readBook().month(now).of(envelope.id);
    final left = status?.available ?? 0;
    if (left < 0) {
      context.toast('Cover the overspending first');
      return;
    }
    if (!await context.confirm(
      title: 'Archive ${envelope.name}?',
      message: left > 0
          ? 'The remaining money goes back to the pool. Its history is kept.'
          : 'Its history is kept.',
      action: 'Archive',
    )) {
      return;
    }
    if (!mounted) return;
    if (left > 0) {
      await context.assign(envelope.id, now, status!.assigned - left);
    }
    if (!mounted) return;
    context.store<Envelope>().update(envelope.copyWith(archived: true));
    context
      ..pop<void>()
      ..toast('${envelope.name} archived');
  }

  void _delete() {
    final envelope = widget.existing!;
    context.pop();
    context.removeWithUndo(envelope, '${envelope.name} deleted');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final symbol = context.watch<PrefsCubit>().state.symbol;
    final tone = Color(_color);
    return FormPage(
      title: existing == null ? 'New envelope' : 'Edit envelope',
      submitLabel: 'Save envelope',
      onSubmit: _save,
      actions: [
        if (existing != null && context.watchBook().canDelete(existing.id))
          IconButton(
            tooltip: 'Delete envelope',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          )
        else if (existing != null && !existing.archived)
          IconButton(
            tooltip: 'Archive envelope',
            onPressed: _archive,
            icon: const Icon(Icons.archive_outlined),
          ),
        const SizedBox(width: 4),
      ],
      children: [
        Row(
          spacing: 14,
          children: [
            IconBadge(
              envelopeIcons[_icon] ?? Icons.mail_rounded,
              color: tone,
              size: 56,
            ),
            Expanded(
              child: TextFormField(
                key: const ValueKey('envelope_name'),
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: _validateName,
              ),
            ),
          ],
        ),
        MoneyField(
          controller: _limit,
          fieldKey: const ValueKey('envelope_limit'),
          label: 'Monthly plan',
          symbol: symbol,
        ),
        Text('Group', style: context.text.titleSmall),
        SegmentedButton<EnvelopeGroup>(
          showSelectedIcon: false,
          segments: [
            for (final g in EnvelopeGroup.values)
              ButtonSegment(value: g, label: Text(g.label, maxLines: 1)),
          ],
          selected: {_group},
          onSelectionChanged: (v) => setState(() => _group = v.first),
        ),
        if (_group == EnvelopeGroup.savings)
          MoneyField(
            controller: _goal,
            label: 'Savings goal (optional)',
            symbol: symbol,
            optional: true,
          )
        else
          Card(
            child: SwitchListTile(
              value: _rollover,
              onChanged: (v) => setState(() => _rollover = v),
              title: const Text('Keep unspent money'),
              subtitle: Text(
                _rollover
                    ? 'It stays here next month'
                    : 'It returns to the pool next month',
              ),
            ),
          ),
        Text('Icon', style: context.text.titleSmall),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final MapEntry(:key, :value) in envelopeIcons.entries)
              IconButton(
                tooltip: 'Icon $key',
                isSelected: key == _icon,
                style: IconButton.styleFrom(
                  backgroundColor: key == _icon
                      ? tone.withValues(alpha: 0.18)
                      : null,
                  foregroundColor: key == _icon ? tone : null,
                ),
                onPressed: () => setState(() => _icon = key),
                icon: Icon(value),
              ),
          ],
        ),
        Text('Colour', style: context.text.titleSmall),
        Wrap(
          spacing: 2,
          children: [
            for (final (i, c) in envelopeColors.indexed)
              IconButton(
                tooltip: 'Colour ${i + 1}',
                onPressed: () => setState(() => _color = c),
                icon: Icon(
                  c == _color ? Icons.check_circle : Icons.circle,
                  color: Color(c),
                  size: 32,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
