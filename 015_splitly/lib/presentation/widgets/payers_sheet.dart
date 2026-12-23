import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/split.dart';
import '../book_context.dart';
import 'common.dart';

/// Chooses one payer with a tap, or several with their amounts.
class PayersSheet extends StatefulWidget {
  const PayersSheet({
    super.key,
    required this.group,
    required this.total,
    required this.initial,
  });

  final Group group;
  final int total;
  final Map<String, int> initial;

  @override
  State<PayersSheet> createState() => _PayersSheetState();
}

class _PayersSheetState extends State<PayersSheet> {
  late bool _several = widget.initial.length > 1;
  late final Map<String, TextEditingController> _amounts = {
    for (final m in widget.group.members)
      m: TextEditingController(
        text: _several && (widget.initial[m] ?? 0) > 0
            ? centsText(widget.initial[m]!)
            : '',
      ),
  };

  @override
  void dispose() {
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, int> get _paid => {
    for (final MapEntry(:key, :value) in _amounts.entries)
      if ((parseCents(value.text) ?? 0) > 0) key: parseCents(value.text)!,
  };

  void _splitEvenly() {
    final shares = splitEqually(widget.total, widget.group.members);
    setState(
      () => shares.forEach((m, cents) => _amounts[m]!.text = centsText(cents)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final format = widget.group.currency.format;
    final left = widget.total - _paid.values.fold<int>(0, (s, v) => s + v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Paid by', style: context.text.titleLarge)),
            TextButton(
              onPressed: () => setState(() => _several = !_several),
              child: Text(_several ? 'One person' : 'Several people'),
            ),
          ],
        ),
        if (!_several)
          for (final m in widget.group.members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: PersonAvatar(m, book: book, size: 38),
              title: Text(book.nameOf(m)),
              trailing:
                  widget.initial.length == 1 && widget.initial.keys.single == m
                  ? Icon(Icons.check_rounded, color: context.colors.primary)
                  : null,
              onTap: () => context.pop({m: widget.total}),
            )
        else ...[
          for (final MapEntry(:key, :value) in _amounts.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  PersonAvatar(key, book: book, size: 38),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(
                      book.nameOf(key),
                      style: context.text.titleSmall,
                    ),
                  ),
                  SizedBox(
                    width: 130,
                    child: TextField(
                      controller: value,
                      textAlign: TextAlign.end,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(hintText: '0.00'),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Gap.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  left == 0
                      ? 'Adds up'
                      : left > 0
                      ? '${format(left)} left'
                      : '${format(-left)} too much',
                  style: context.text.titleSmall?.copyWith(
                    color: left == 0
                        ? balanceColor(context, 1)
                        : context.colors.error,
                  ),
                ),
              ),
              TextButton(
                onPressed: _splitEvenly,
                child: const Text('Everyone the same'),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          FilledButton(
            onPressed: left == 0 && widget.total > 0
                ? () => context.pop(_paid)
                : null,
            child: const Text('Save'),
          ),
        ],
      ],
    );
  }
}
