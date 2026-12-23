import 'package:propertypro/core/core.dart';

import '../../domain/market.dart';
import '../../domain/property.dart';
import '../market_scope.dart';
import 'money_widgets.dart';
import 'tone.dart';

/// Six key figures of a home.
class FactGrid extends StatelessWidget {
  const FactGrid(this.home, {super.key});

  final Property home;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final facts = [
      (Icons.bed_outlined, '${home.beds}', 'bedrooms'),
      (Icons.bathtub_outlined, '${home.baths}', 'bathrooms'),
      (Icons.square_foot_rounded, market.size(home.sqft), 'inside'),
      (home.type.icon, home.type.label, 'type'),
      (Icons.calendar_today_outlined, '${home.year}', 'built'),
      (Icons.sell_outlined, market.perSize(home.pricePerSqft), 'unit price'),
    ];
    Widget row(int from) => Row(
      children: [
        for (final (icon, value, label) in facts.skip(from).take(3))
          Expanded(
            child: Column(
              spacing: 2,
              children: [
                Icon(icon, size: 21, color: context.colors.primary),
                const SizedBox(height: 2),
                FittedBox(child: Text(value, style: context.text.titleSmall)),
                Text(
                  label,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      child: Column(spacing: Gap.lg, children: [row(0), row(3)]),
    );
  }
}

/// Private note on a saved home.
class NoteCard extends StatelessWidget {
  const NoteCard(this.saved, {super.key});

  final SavedHome saved;

  Future<void> _edit(BuildContext context) async {
    final note = await context.sheet<String>((_) => _NoteForm(saved.note));
    if (note == null || !context.mounted) return;
    await context.read<CollectionCubit<SavedHome>>().update(
      SavedHome(id: saved.id, savedAt: saved.savedAt, note: note),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.lg),
    child: AppCard(
      color: context.colors.tertiary.withValues(alpha: 0.12),
      onTap: () => _edit(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.md,
        children: [
          const Icon(Icons.sticky_note_2_outlined, size: 21),
          Expanded(
            child: Text(
              saved.note.isEmpty
                  ? 'Add a private note about this home'
                  : saved.note,
              style: context.text.bodyMedium,
            ),
          ),
          const Icon(Icons.edit_outlined, size: 18),
        ],
      ),
    ),
  );
}

class _NoteForm extends StatefulWidget {
  const _NoteForm(this.initial);

  final String initial;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Gap.lg,
    children: [
      Text('Your note', style: context.text.titleLarge),
      TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        decoration: const InputDecoration(
          hintText: 'Questions, first impressions, commute time',
        ),
      ),
      FilledButton(
        onPressed: () => context.pop(_text.text.trim()),
        child: const Text('Save note'),
      ),
    ],
  );
}

/// Asking price on a scale of the estimated range.
class EstimateCard extends StatelessWidget {
  const EstimateCard(this.home, this.estimate, {super.key});

  final Property home;
  final Estimate estimate;

  @override
  Widget build(BuildContext context) {
    final difference = home.price - estimate.middle;
    final share = difference / estimate.middle;
    final (verdict, color) = share > 0.05
        ? ('Above similar homes', const Color(0xFFB45309))
        : share < -0.05
        ? ('Below similar homes', const Color(0xFF15803D))
        : ('In line with similar homes', const Color(0xFF1E40AF));
    final tone = context.tone(color);
    // The scale runs 30% either side of the middle.
    final position = ((share + 0.3) / 0.6).clamp(0.02, 0.98);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(verdict, style: context.text.titleMedium?.copyWith(color: tone)),
          const SizedBox(height: 4),
          Text(
            'Estimated ${dollars(estimate.low)} to ${dollars(estimate.high)}',
          ),
          const SizedBox(height: Gap.lg),
          SizedBox(
            height: 22,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Positioned(
                    left: box.maxWidth * (0.25 / 0.6),
                    width: box.maxWidth * (0.1 / 0.6),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (box.maxWidth - 18) * position,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: tone,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.colors.surfaceContainerLow,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Based on asking prices of ${estimate.comparables.length} similar '
            'homes. This is not a valuation.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class PriceHistory extends StatelessWidget {
  const PriceHistory(this.home, {super.key});

  final Property home;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        for (final (i, p) in home.prices.indexed.toList().reversed)
          AmountRow(
            i == 0
                ? 'Listed ${Fmt.date(p.at)}'
                : '${p.price < home.prices[i - 1].price ? 'Reduced' : 'Raised'}'
                      ' ${Fmt.date(p.at)}',
            i == 0
                ? dollars(p.price)
                : '${dollars(p.price)}  '
                      '(${Fmt.percent(p.price / home.prices[i - 1].price - 1, decimals: 1)})',
          ),
      ],
    ),
  );
}
