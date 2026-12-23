import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/payment.dart';
import '../travel_context.dart';

/// Keeps a conversion with a note.
class SaveConversionSheet extends StatefulWidget {
  const SaveConversionSheet({
    super.key,
    required this.from,
    required this.amount,
  });

  final Currency from;
  final double amount;

  @override
  State<SaveConversionSheet> createState() => _SaveConversionSheetState();
}

class _SaveConversionSheetState extends State<SaveConversionSheet> {
  final _note = TextEditingController();
  late final List<Currency> _targets = context
      .read<CollectionCubit<Currency>>()
      .items
      .where((c) => c.favourite && c.id != widget.from.id)
      .toList();
  late Currency? _to = _targets.contains(context.home)
      ? context.home
      : _targets.firstOrNull;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(Currency to) async {
    final saved = await context.read<CollectionCubit<SavedConversion>>().add(
      SavedConversion(
        id: newId(),
        from: widget.from.id,
        to: to.id,
        amount: widget.amount,
        result: to.round(widget.from.convert(widget.amount, to)),
        date: DateTime.now(),
        note: _note.text.trim(),
      ),
    );
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('Conversion saved');
  }

  @override
  Widget build(BuildContext context) {
    final to = _to;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('Save conversion', style: context.text.titleLarge),
        if (to == null)
          const Text('Star another currency in Rates first.')
        else ...[
          Text(
            '${widget.from.format(widget.amount)} is '
            '${to.format(widget.from.convert(widget.amount, to))}',
            style: context.text.headlineSmall,
          ),
          ChoiceChips<Currency>(
            values: _targets,
            selected: to,
            labelOf: (c) => c.id,
            onSelected: (c) => setState(() => _to = c),
          ),
          TextField(
            controller: _note,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'What is it for?',
            ),
          ),
          FilledButton(
            onPressed: () => _save(to),
            child: const Text('Save conversion'),
          ),
        ],
      ],
    );
  }
}
