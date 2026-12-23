import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/order.dart';
import '../widgets/product_thumb.dart';
import '../widgets/species_sheet.dart';

/// Reports a plant that arrived unwell, within the guarantee.
class ClaimPage extends StatefulWidget {
  const ClaimPage({super.key, required this.order, required this.line});

  final Order order;
  final CartLine line;

  @override
  State<ClaimPage> createState() => _ClaimPageState();
}

class _ClaimPageState extends State<ClaimPage> {
  final _note = TextEditingController();
  ClaimProblem? _problem;
  ClaimResolution _resolution = ClaimResolution.replacement;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(ClaimProblem problem) async {
    final now = DateTime.now();
    if (!widget.order.canClaim(widget.line, now)) {
      context.toast('The guarantee has ended');
      return;
    }
    final isSaved = await context.read<CollectionCubit<Order>>().update(
      widget.order.copyWith(
        claims: [
          ...widget.order.claims,
          Claim(
            lineId: widget.line.id,
            problem: problem,
            resolution: _resolution,
            at: now,
            note: _note.text.trim(),
          ),
        ],
      ),
    );
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('Claim accepted');
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    return Scaffold(
      appBar: AppBar(title: const Text('Report a problem')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            spacing: Gap.md,
            children: [
              ProductThumb(productId: widget.line.productId, size: 72),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.line.name, style: context.text.titleMedium),
                    Text(
                      'Guaranteed until '
                      '${Fmt.weekday(widget.order.guaranteedUntil)}',
                      style: context.text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader('What happened?'),
          for (final option in ClaimProblem.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(option.label),
              leading: Icon(
                option == problem
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: option == problem ? context.colors.primary : null,
              ),
              onTap: () => setState(() => _problem = option),
            ),
          const SectionHeader('How can we fix it?'),
          for (final option in ClaimResolution.values)
            RadioTileRow(
              title: option.label,
              subtitle: option == ClaimResolution.refund
                  ? '${Fmt.money(widget.order.refundFor(widget.line))} back to '
                        'you'
                  : 'Ships with the next van, free of charge',
              isSelected: option == _resolution,
              onTap: () => setState(() => _resolution = option),
            ),
          const SizedBox(height: Gap.sm),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            maxLength: 200,
            decoration: const InputDecoration(
              hintText: 'Anything our growers should know',
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: problem == null ? null : () => _send(problem),
          child: Text(problem == null ? 'Choose what happened' : 'Send claim'),
        ),
      ),
    );
  }
}
