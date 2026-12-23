import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/people.dart';
import '../../domain/split.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import '../widgets/receipt_items.dart';

/// Editor for all ways to split an amount. Pops the finished [SplitDraft].
class SplitPage extends StatefulWidget {
  const SplitPage({
    super.key,
    required this.group,
    required this.total,
    required this.initial,
  });

  final Group group;
  final int total;
  final SplitDraft initial;

  @override
  State<SplitPage> createState() => _SplitPageState();
}

class _SplitPageState extends State<SplitPage> {
  late SplitMode _mode =
      widget.initial.values.isEmpty && widget.initial.mode == SplitMode.equal
      ? context.readPreferences().splitMode
      : widget.initial.mode;
  late final Map<SplitMode, Map<String, num>> _values = {
    for (final mode in SplitMode.values) mode: _start(mode),
  };
  late List<ReceiptItem> _items = [...widget.initial.items];

  List<String> get _members => widget.group.members;

  /// Sensible starting point when switching to [mode].
  Map<String, num> _start(SplitMode mode) {
    if (mode == widget.initial.mode && widget.initial.values.isNotEmpty) {
      return {...widget.initial.values};
    }
    final shares = widget.initial.sharesOf(widget.total, _members);
    return switch (mode) {
      SplitMode.equal || SplitMode.weights => {
        for (final m in _members)
          m: shares.isEmpty || shares[m] != null ? 1 : 0,
      },
      SplitMode.exact => shares,
      SplitMode.percent => splitByWeights(100, shares),
      SplitMode.items => const {},
    };
  }

  SplitDraft get _draft => SplitDraft(
    mode: _mode,
    values: _mode == SplitMode.items ? const {} : _values[_mode]!,
    items: _mode == SplitMode.items ? _items : const [],
  );

  void _set(String member, num value) =>
      setState(() => _values[_mode]![member] = value);

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final format = widget.group.currency.format;
    final draft = _draft;
    final problem = draft.problem(widget.total, format);
    final shares = draft.sharesOf(widget.total, _members);
    return Scaffold(
      appBar: AppBar(title: Text('Split ${format(widget.total)}')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                problem ?? 'Adds up to ${format(widget.total)}',
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  color: problem == null
                      ? balanceColor(context, 1)
                      : context.colors.error,
                ),
              ),
              const SizedBox(height: Gap.sm),
              FilledButton(
                onPressed: problem == null ? () => context.pop(draft) : null,
                child: const Text('Use this split'),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ChoiceChips<SplitMode>(
            values: SplitMode.values,
            labelOf: (m) => m.label,
            selected: _mode,
            onSelected: (m) => setState(() => _mode = m),
          ),
          const SizedBox(height: Gap.sm),
          Muted(_mode.help),
          const SizedBox(height: Gap.lg),
          if (_mode == SplitMode.items) ...[
            ReceiptItems(
              items: _items,
              group: widget.group,
              total: widget.total,
              onChanged: (items) => setState(() => _items = items),
            ),
            const SectionHeader('Each person pays'),
          ],
          for (final m in _members)
            _MemberRow(
              id: m,
              book: book,
              share: shares[m] ?? 0,
              currency: widget.group.currency,
              mode: _mode,
              value: _values[_mode]![m] ?? 0,
              onChanged: (v) => _set(m, v),
            ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.id,
    required this.book,
    required this.share,
    required this.currency,
    required this.mode,
    required this.value,
    required this.onChanged,
  });

  final String id;
  final TabBook book;
  final int share;
  final Currency currency;
  final SplitMode mode;
  final num value;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        PersonAvatar(id, book: book, size: 40),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                id == me ? 'You' : book.fullNameOf(id),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              if (mode != SplitMode.exact) Muted(currency.format(share)),
            ],
          ),
        ),
        switch (mode) {
          SplitMode.equal => Checkbox(
            value: value > 0,
            onChanged: (v) => onChanged(v ?? false ? 1 : 0),
          ),
          SplitMode.weights => QuantityStepper(
            value: value.round(),
            min: 0,
            max: 20,
            onChanged: onChanged,
          ),
          SplitMode.exact || SplitMode.percent => _ValueField(
            key: ValueKey('$mode-$id'),
            isPercent: mode == SplitMode.percent,
            initial: value,
            onChanged: onChanged,
          ),
          SplitMode.items => const SizedBox.shrink(),
        },
      ],
    ),
  );
}

/// Number input for an amount or a percentage.
class _ValueField extends StatefulWidget {
  const _ValueField({
    super.key,
    required this.isPercent,
    required this.initial,
    required this.onChanged,
  });

  final bool isPercent;
  final num initial;
  final ValueChanged<num> onChanged;

  @override
  State<_ValueField> createState() => _ValueFieldState();
}

class _ValueFieldState extends State<_ValueField> {
  late final _text = TextEditingController(
    text: widget.initial == 0
        ? ''
        : widget.isPercent
        ? '${widget.initial}'
        : centsText(widget.initial.round()),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 124,
    child: TextField(
      controller: _text,
      textAlign: TextAlign.end,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (text) => widget.onChanged(
        widget.isPercent
            ? (double.tryParse(text.trim()) ?? 0).clamp(0, 1000)
            : parseCents(text) ?? 0,
      ),
      decoration: InputDecoration(
        hintText: widget.isPercent ? '0' : '0.00',
        suffixText: widget.isPercent ? '%' : null,
      ),
    ),
  );
}
