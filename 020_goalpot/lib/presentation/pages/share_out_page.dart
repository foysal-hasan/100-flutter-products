import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/sharing_out.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import '../widgets/pot_jar.dart';

/// Splits one amount, such as a pay cheque, over all open pots.
class ShareOutPage extends StatefulWidget {
  const ShareOutPage({super.key});

  @override
  State<ShareOutPage> createState() => _ShareOutPageState();
}

class _ShareOutPageState extends State<ShareOutPage> {
  final _amount = TextEditingController(text: '500');
  final _left = <String>{};
  ShareMode _mode = ShareMode.need;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save(Map<String, double> parts) {
    final now = DateTime.now();
    final entries = [
      for (final MapEntry(:key, :value) in parts.entries)
        if (value > 0)
          Entry(
            id: newId(),
            goalId: key,
            amount: value,
            date: now,
            note: 'Shared out',
          ),
    ];
    if (entries.isEmpty) return;
    context
      ..pop<void>()
      ..addEntries(entries, 'Shared over ${entries.length} pots');
  }

  @override
  Widget build(BuildContext context) {
    final open = context
        .watchPots()
        .where((p) => p.goal.isActive && !p.isComplete)
        .toList();
    final result = shareOut(
      MoneyField.parse(_amount.text),
      open.where((p) => !_left.contains(p.goal.id)).toList(),
      _mode,
    );
    if (open.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Share out money')),
        body: const EmptyState(
          icon: Icons.celebration_outlined,
          title: 'Every pot is full',
        ),
      );
    }
    return FormPage(
      title: 'Share out money',
      submitLabel: 'Put it into the pots',
      onSubmit: () => _save(result.parts),
      header: result.rest > 0
          ? Text(
              '${context.money(result.rest)} does not fit and stays with you',
              style: context.text.titleSmall,
            )
          : null,
      children: [
        MoneyField(
          controller: _amount,
          fieldKey: const ValueKey('share_amount'),
          label: 'Amount',
          symbol: context.prefs.symbol,
          onChanged: (_) => setState(() {}),
        ),
        SegmentedButton<ShareMode>(
          showSelectedIcon: false,
          segments: [
            for (final m in ShareMode.values)
              ButtonSegment(value: m, label: Text(m.label, maxLines: 1)),
          ],
          selected: {_mode},
          onSelectionChanged: (v) => setState(() => _mode = v.first),
        ),
        Text(
          _mode.hint,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        ListCard(
          indent: 64,
          children: [
            for (final p in open)
              _PartRow(
                progress: p,
                part: result.parts[p.goal.id] ?? 0,
                included: !_left.contains(p.goal.id),
                onToggle: () => setState(() {
                  if (!_left.remove(p.goal.id)) _left.add(p.goal.id);
                }),
              ),
          ],
        ),
      ],
    );
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow({
    required this.progress,
    required this.part,
    required this.included,
    required this.onToggle,
  });

  final GoalProgress progress;
  final double part;
  final bool included;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final after = p.goal.target <= 0 ? 0.0 : (p.saved + part) / p.goal.target;
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        child: Row(
          spacing: 12,
          children: [
            Opacity(
              opacity: included ? 1 : 0.4,
              child: PotJar(progress: p, height: 46),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.goal.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    included
                        ? '${Fmt.percent(p.ratio)} to ${Fmt.percent(after)}'
                        : 'Left out',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(context.money(part), style: context.text.titleSmall),
            Checkbox(
              value: included,
              semanticLabel: 'Include ${p.goal.name}',
              onChanged: (_) => onToggle(),
            ),
          ],
        ),
      ),
    );
  }
}
