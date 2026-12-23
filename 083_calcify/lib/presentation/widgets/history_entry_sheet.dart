import 'package:calcify/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/calculation.dart';
import 'shared.dart';

/// Reuse, copy, pin or annotate one calculation.
class HistoryEntrySheet extends StatefulWidget {
  const HistoryEntrySheet({super.key, required this.id, required this.onReuse});

  final String id;
  final ValueChanged<String> onReuse;

  @override
  State<HistoryEntrySheet> createState() => _HistoryEntrySheetState();
}

class _HistoryEntrySheetState extends State<HistoryEntrySheet> {
  late final _note = TextEditingController(
    text: context.read<CollectionCubit<Calculation>>().byId(widget.id)?.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _reuse(String expression) {
    widget.onReuse(expression.replaceFirst('-', '−'));
    context.pop<void>();
  }

  Future<void> _copy(Calculation item) async {
    await Clipboard.setData(
      ClipboardData(text: '${item.expression} = ${item.result}'),
    );
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast('Copied');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Calculation>>();
    final item = cubit.byId(widget.id);
    if (item == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.expression,
          style: context.text.titleMedium
              ?.copyWith(color: context.colors.onSurfaceVariant)
              .maths,
        ),
        Text('= ${item.result}', style: context.text.headlineMedium),
        Text(
          '${Fmt.weekday(item.createdAt)} at ${Fmt.time(item.createdAt)}',
          style: context.text.bodySmall,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => cubit.update(item.copyWith(note: v.trim())),
          decoration: const InputDecoration(labelText: 'Note'),
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _reuse(item.expression),
                child: const Text('Edit again'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => _reuse(item.result),
                child: const Text('Use result'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () =>
                  cubit.update(item.copyWith(isPinned: !item.isPinned)),
              icon: Icon(
                item.isPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
              ),
              label: Text(item.isPinned ? 'Unpin' : 'Pin'),
            ),
            TextButton.icon(
              onPressed: () => _copy(item),
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copy'),
            ),
          ],
        ),
      ],
    );
  }
}
