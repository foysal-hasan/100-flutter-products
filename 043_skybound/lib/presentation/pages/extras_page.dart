import 'package:skybound/core/core.dart';

import '../../domain/draft.dart';
import '../cubits/draft_cubit.dart';
import '../flyer_context.dart';
import '../widgets/rows.dart';
import 'review_page.dart';

class ExtrasPage extends StatelessWidget {
  const ExtrasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<DraftCubit>();
    final draft = cubit.state;
    if (draft == null) return const Scaffold();
    final included = draft.family.bags * draft.passengers.length;
    final flights = plural(draft.flights.length, 'flight');
    return Scaffold(
      appBar: AppBar(title: const Text('Extras')),
      bottomNavigationBar: StepBar(
        label: 'Trip so far',
        value: dollars(draft.subtotal(DateTime.now())),
        action: 'Review',
        onPressed: () => context.push<void>(const ReviewPage()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.luggage_rounded, color: context.colors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Checked bags',
                        style: context.text.titleMedium,
                      ),
                    ),
                    QuantityStepper(
                      value: draft.bags,
                      min: 0,
                      max: 6,
                      onChanged: (v) =>
                          cubit.change((d) => d.copyWith(bags: v)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  included == 0
                      ? 'Your Light fare has no checked bags.'
                      : 'Your fare includes ${plural(included, 'bag')}. Add '
                            'more if you need them.',
                ),
                const SizedBox(height: 4),
                Text(
                  '${dollars(TripDraft.bagPrice)} per bag and flight, '
                  'up to 23 kg',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.bolt_rounded,
                color: context.colors.primary,
              ),
              title: Text('Priority boarding', style: context.text.titleMedium),
              subtitle: Text(
                '${dollars(TripDraft.priorityPrice)} per person and flight. '
                'Board first and keep your bag with you.',
              ),
              value: draft.hasPriority,
              onChanged: (v) => cubit.change((d) => d.copyWith(hasPriority: v)),
            ),
          ),
          const SectionHeader('Added so far'),
          AppCard(
            child: Column(
              children: [
                ValueRow('Seats', dollars(draft.seatCost)),
                ValueRow('Bags, $flights', dollars(draft.bagCost)),
                ValueRow('Priority, $flights', dollars(draft.priorityCost)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
