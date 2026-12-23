import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/draft.dart';
import '../../domain/fares.dart';
import '../cubits/draft_cubit.dart';
import '../flyer_context.dart';
import '../widgets/flight_card.dart';
import '../widgets/globe.dart';
import '../widgets/route_line.dart';
import '../widgets/rows.dart';
import 'passengers_page.dart';

/// Review of the chosen flights and choice of the fare family.
class FarePage extends StatelessWidget {
  const FarePage({super.key});

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<DraftCubit>().state;
    if (draft == null) return const Scaffold();
    final today = DateTime.now();
    return Scaffold(
      bottomNavigationBar: StepBar(
        label: plural(draft.query.travellers, 'traveller'),
        value: dollars(draft.faresIn(today)),
        action: 'Continue',
        onPressed: () => context.push<void>(const PassengersPage()),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF0B1B4D),
            title: const Text(
              'Your flights',
              style: TextStyle(color: Colors.white),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: RouteGlobe(
                from: Airport.of(draft.query.from),
                to: Airport.of(draft.query.to),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverList.list(
              children: [
                for (final (flight, date) in draft.flights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AirlineMark(flight, size: 30),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${Fmt.weekday(date)}, ${flight.number}',
                                  style: context.text.titleSmall,
                                ),
                              ),
                              Text(
                                flight.aircraft,
                                style: context.text.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          RouteLine(flight),
                        ],
                      ),
                    ),
                  ),
                const SectionHeader('Choose your fare'),
                for (final family in FareFamily.values)
                  _FareCard(draft: draft, family: family),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FareCard extends StatelessWidget {
  const _FareCard({required this.draft, required this.family});

  final TripDraft draft;
  final FareFamily family;

  @override
  Widget build(BuildContext context) {
    final isSelected = draft.family == family;
    final today = DateTime.now();
    final cost = draft.copyWith(family: family).faresIn(today);
    final fee = family.changeFee;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: isSelected,
        button: true,
        child: Material(
          color: isSelected
              ? context.colors.primary.withValues(alpha: 0.07)
              : context.colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isSelected
                  ? context.colors.primary
                  : context.colors.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.read<DraftCubit>().change(
              (d) => d.copyWith(family: family),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          family.label,
                          style: context.text.titleMedium,
                        ),
                      ),
                      Text(dollars(cost), style: context.text.titleMedium),
                    ],
                  ),
                  _Perk(
                    family.bags > 0,
                    family.bags == 0
                        ? 'Cabin bag only'
                        : '${plural(family.bags, 'checked bag')} each',
                  ),
                  _Perk(
                    fee != null,
                    fee == null
                        ? 'No changes'
                        : fee == 0
                        ? 'Free changes'
                        : 'Changes for ${dollars(fee)} each',
                  ),
                  _Perk(family.refund > 0, switch (family.refund) {
                    0 => 'Not refundable',
                    1 => 'Full refund until departure',
                    final share => '${Fmt.percent(share)} refund',
                  }),
                  if (family.freeSeats) const _Perk(true, 'Any seat for free'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk(this.isIncluded, this.text);

  final bool isIncluded;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Icon(
        isIncluded ? Icons.check_rounded : Icons.close_rounded,
        size: 18,
        color: isIncluded
            ? const Color(0xFF16A34A)
            : context.colors.onSurfaceVariant,
      ),
      Expanded(child: Text(text)),
    ],
  );
}
