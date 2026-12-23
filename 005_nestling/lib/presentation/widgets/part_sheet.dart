import 'package:nestling/core/core.dart';

import '../../domain/assembly.dart';
import '../../domain/furniture.dart';

/// Requests a missing or broken part for one owned item.
class PartSheet extends StatefulWidget {
  const PartSheet({super.key, required this.itemId, required this.parts});

  final String itemId;
  final List<Part> parts;

  @override
  State<PartSheet> createState() => _PartSheetState();
}

class _PartSheetState extends State<PartSheet> {
  late Part _part = widget.parts.first;
  int _quantity = 1;

  Future<void> _send() async {
    final isSaved = await context.read<CollectionCubit<PartRequest>>().add(
      PartRequest(
        id: newId(),
        itemId: widget.itemId,
        code: _part.code,
        name: _part.name,
        quantity: _quantity,
        requestedAt: DateTime.now(),
      ),
    );
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('${_part.name} is on its way, free of charge');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('What do you need?', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final part in widget.parts)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            part == _part
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: part == _part ? context.colors.primary : null,
          ),
          title: Text(part.name),
          subtitle: Text('${part.code}, ${part.count} in the box'),
          onTap: () => setState(() {
            _part = part;
            _quantity = 1;
          }),
        ),
      const SizedBox(height: Gap.sm),
      Row(
        children: [
          Expanded(child: Text('How many?', style: context.text.titleSmall)),
          QuantityStepper(
            value: _quantity,
            max: _part.count,
            onChanged: (value) => setState(() => _quantity = value),
          ),
        ],
      ),
      const SizedBox(height: Gap.xl),
      FilledButton(onPressed: _send, child: const Text('Send it for free')),
    ],
  );
}
