import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/people.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import '../widgets/friend_sheet.dart';

/// Creates a group, or edits [group].
class GroupFormPage extends StatefulWidget {
  const GroupFormPage({super.key, this.group});

  final Group? group;

  @override
  State<GroupFormPage> createState() => _GroupFormPageState();
}

class _GroupFormPageState extends State<GroupFormPage> {
  static const _colors = [
    0xFF6C5CE7,
    0xFFE8635F,
    0xFF00936F,
    0xFFD9822B,
    0xFF2F7FB8,
    0xFFC2478F,
    0xFF4B5563,
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.group?.name);
  late GroupKind _kind = widget.group?.kind ?? GroupKind.trip;
  late int _color = widget.group?.color ?? _colors.first;
  late final List<String> _members = [
    ...widget.group?.members ?? const [me],
  ];
  late Currency _currency =
      widget.group?.currency ?? context.readPreferences().currency;
  late bool _simplifies = widget.group?.simplifies ?? true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    if (!_members.contains(id)) {
      setState(() => _members.add(id));
      return;
    }
    final group = widget.group;
    final problem = group == null
        ? null
        : context.readBook().leaveProblem(group, id);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    setState(() => _members.remove(id));
  }

  Future<void> _save() async {
    setState(
      () => _error = _members.length < 2 ? 'Add at least one person' : null,
    );
    if (!_form.currentState!.validate() || _error != null) return;
    final cubit = context.read<CollectionCubit<Group>>();
    final group = Group(
      id: widget.group?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
      color: _color,
      members: _members,
      currency: _currency,
      simplifies: _simplifies,
      isArchived: widget.group?.isArchived ?? false,
    );
    final saved = await (widget.group == null
        ? cubit.add(group)
        : cubit.update(group));
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _archive() async {
    final cubit = context.read<CollectionCubit<Group>>();
    final group = widget.group!;
    if (!group.isArchived && !context.readBook().isSettled(group)) {
      context.toast('Settle up before you archive ${group.name}');
      return;
    }
    final next = group.copyWith(isArchived: !group.isArchived);
    if (!await cubit.update(next) || !mounted) return;
    context
      ..undoable(
        '${group.name} ${next.isArchived ? 'archived' : 'is active again'}',
        () => cubit.update(group),
      )
      ..pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<Group>>();
    final group = widget.group!;
    if (!await cubit.remove(group.id) || !mounted) return;
    context.undoable('${group.name} deleted', () => cubit.add(group));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final group = widget.group;
    final hasExpenses = group != null && book.expensesOf(group.id).isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(group == null ? 'New group' : 'Edit group')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              key: const ValueKey('name'),
              controller: _name,
              maxLength: 32,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Group name'),
            ),
            ChoiceChips<GroupKind>(
              values: GroupKind.values,
              labelOf: (k) => k.label,
              selected: _kind,
              onSelected: (k) => setState(() => _kind = k),
            ),
            const SizedBox(height: Gap.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (i, c) in _colors.indexed)
                  Semantics(
                    button: true,
                    selected: c == _color,
                    label: 'Colour ${i + 1}',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _color = c),
                      child: CircleAvatar(
                        radius: 19,
                        backgroundColor: Color(c),
                        child: c == _color
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            SectionHeader(
              _members.length == 1 ? 'Only you' : '${_members.length} people',
              actionLabel: 'New person',
              onAction: () async {
                final id = await context.sheet<String>(
                  (_) => const FriendSheet(),
                );
                if (id != null && mounted) setState(() => _members.add(id));
              },
            ),
            if (_error != null)
              Text(
                _error!,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            Wrap(
              spacing: Gap.sm,
              children: [
                for (final p in book.people)
                  FilterChip(
                    avatar: PersonAvatar(p.id, book: book, size: 24),
                    showCheckmark: false,
                    label: Text(
                      p.name,
                      style: TextStyle(
                        color: _members.contains(p.id)
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _members.contains(p.id),
                    onSelected: (_) => _toggle(p.id),
                  ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            PickerRow(
              label: 'Currency',
              value: '${_currency.code} ${_currency.symbol}',
              leading: const Icon(Icons.payments_outlined, size: 20),
              // Amounts are not converted, so it is fixed after the first one.
              onTap: hasExpenses
                  ? null
                  : () async {
                      final currency = await pickOption<Currency>(
                        context,
                        title: 'Currency',
                        values: Currency.values,
                        selected: _currency,
                        labelOf: (c) => '${c.code} ${c.symbol}',
                      );
                      if (currency != null && mounted) {
                        setState(() => _currency = currency);
                      }
                    },
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text('Combine debts'),
              subtitle: const Text(
                'Fewer payments, sometimes to someone you did not owe.',
              ),
              value: _simplifies,
              onChanged: (v) => setState(() => _simplifies = v),
            ),
            const SizedBox(height: Gap.lg),
            FilledButton(onPressed: _save, child: const Text('Save group')),
            if (group != null) ...[
              const SizedBox(height: Gap.sm),
              TextButton(
                onPressed: _archive,
                child: Text(
                  group.isArchived ? 'Make active again' : 'Archive group',
                ),
              ),
              if (!hasExpenses)
                TextButton(
                  onPressed: _delete,
                  child: const Text('Delete group'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
