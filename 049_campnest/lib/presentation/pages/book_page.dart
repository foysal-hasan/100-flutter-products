import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../camp_desk.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/plot_map.dart';
import '../widgets/stay_calendar.dart';
import 'checkout_page.dart';

/// Dates, party and plot for a new stay or a change to [existing].
class BookPage extends StatefulWidget {
  const BookPage({
    super.key,
    required this.site,
    this.initialDates,
    this.existing,
  });

  final Campsite site;
  final StayDates? initialDates;
  final Booking? existing;

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  late StayDraft _draft = widget.existing?.draft ?? _fresh();

  StayDraft _fresh() {
    final settings = context.read<SettingsCubit>().state;
    final now = DateTime.now();
    final start = widget.site.nextOpen(
      DateTime(now.year, now.month, now.day + 7),
    );
    final petsAllowed = widget.site.amenities.contains(Amenity.pets);
    return StayDraft(
      dates:
          widget.initialDates ??
          StayDates(
            start,
            widget.site.minNights < 2 ? 2 : widget.site.minNights,
          ),
      guests: settings.guests,
      pets: petsAllowed ? settings.pets : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final site = widget.site;
    final existing = widget.existing;
    final occupied = context.watchOccupied(ignoreBookingId: existing?.id);
    final taken = takenPlots(occupied, site.id, _draft.dates);
    final plot = taken.contains(_draft.plot?.number) ? null : _draft.plot;
    final draft = _draft.copyWith(plot: () => plot);
    final clash = clashingBooking(
      context.watch<CollectionCubit<Booking>>().items,
      draft.dates,
      ignoreId: existing?.id,
    );
    final problem =
        datesProblem(site, draft.dates, DateTime.now()) ??
        (clash == null
            ? null
            : 'You are at ${clash.siteName} during these dates') ??
        partyProblem(site, draft);
    final quote = StayQuote.of(site, draft);
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? site.name : 'Change your stay'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (problem != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    problem,
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: problem != null || plot == null
                    ? null
                    : () => context.push<void>(
                        CheckoutPage(
                          site: site,
                          draft: draft,
                          existing: existing,
                        ),
                      ),
                child: Text(
                  plot == null
                      ? 'Choose a plot'
                      : 'Continue, ${cents(quote.total)}',
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(12),
            child: StayCalendar(
              site: site,
              occupied: occupied,
              dates: draft.dates,
              onChanged: (d) =>
                  setState(() => _draft = _draft.copyWith(dates: d)),
            ),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                _Counter(
                  label: 'Guests',
                  hint: 'Two included, then \$4 a night',
                  value: draft.guests,
                  min: 1,
                  max: 6,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(guests: v)),
                ),
                const Divider(),
                _Counter(
                  label: 'Pets',
                  hint: site.amenities.contains(Amenity.pets)
                      ? '\$5 per stay each'
                      : 'Not allowed at this site',
                  value: draft.pets,
                  min: 0,
                  max: site.amenities.contains(Amenity.pets) ? 3 : 0,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(pets: v)),
                ),
              ],
            ),
          ),
          SectionHeader('Pick your plot, ${Plot.count - taken.length} free'),
          PlotMap(
            taken: taken,
            selected: plot,
            vansAllowed: site.amenities.contains(Amenity.power),
            onSelected: (p) =>
                setState(() => _draft = _draft.copyWith(plot: () => p)),
          ),
          const SizedBox(height: Gap.md),
          _PlotLegend(site: site, draft: draft),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.label,
    required this.hint,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.text.titleMedium),
              Text(
                hint,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        QuantityStepper(value: value, min: min, max: max, onChanged: onChanged),
      ],
    ),
  );
}

class _PlotLegend extends StatelessWidget {
  const _PlotLegend({required this.site, required this.draft});

  final Campsite site;
  final StayDraft draft;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 10,
      children: [
        for (final (plot, label) in const [
          (Plot(1), 'Waterfront tent pitch'),
          (Plot(5), 'Tent pitch'),
          (Plot(9), 'Campervan with power'),
          (Plot(13), 'Cabin'),
        ])
          if (plot.type != PlotType.van ||
              site.amenities.contains(Amenity.power))
            Row(
              spacing: 12,
              children: [
                Icon(
                  plot.type.icon,
                  size: 20,
                  color:
                      draft.plot?.type == plot.type &&
                          draft.plot?.isWaterfront == plot.isWaterfront
                      ? context.colors.primary
                      : context.colors.onSurfaceVariant,
                ),
                Expanded(child: Text(label)),
                Text(
                  '${cents(nightRate(site, plot, draft.dates.start))} a night',
                  style: context.text.titleSmall,
                ),
              ],
            ),
      ],
    ),
  );
}
