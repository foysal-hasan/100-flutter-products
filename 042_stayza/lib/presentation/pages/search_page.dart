import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/search.dart';
import '../cubits/preferences_cubit.dart';
import '../stay_context.dart';
import 'calendar_page.dart';

/// Where, when and who. Pops with the updated filter.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.filter});

  final StayFilter filter;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _query = TextEditingController(text: widget.filter.query);
  late DateSpan? _dates = widget.filter.dates;
  late int _guests = widget.filter.guests > 1
      ? widget.filter.guests
      : context.read<PreferencesCubit>().state.adults;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  StayFilter get _result => widget.filter.withSearch(
    query: _query.text.trim(),
    guests: _guests,
    dates: _dates,
  );

  Future<void> _pickDates() async {
    final picked = await context.push<DateSpan>(
      CalendarPage(initial: _dates, title: 'When?'),
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  @override
  Widget build(BuildContext context) {
    final homes = context.watch<ListingCubit>().items;
    final places = {for (final l in homes) l.place}.toList()..sort();
    final needle = _query.text.trim().toLowerCase();
    final suggestions = places
        .where((p) => p.toLowerCase().contains(needle) && p != _query.text)
        .take(6)
        .toList();
    final count = searchStays(
      homes,
      _result,
      bookings: context.watch<BookingCubit>().items,
      reviews: const [],
    ).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Search homes')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _query.clear();
                  _dates = null;
                  _guests = 1;
                }),
                child: const Text('Clear all'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.pop(_result),
                  child: Text('Show ${plural(count, 'home')}'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SearchField(
            controller: _query,
            hint: 'City, country or home',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final place in suggestions)
                ActionChip(
                  avatar: const Icon(Icons.place_outlined, size: 18),
                  label: Text(place),
                  onPressed: () => setState(() => _query.text = place),
                ),
            ],
          ),
          const SectionHeader('When'),
          AppCard(
            onTap: _pickDates,
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _dates == null
                        ? 'Any dates'
                        : '${spanLabel(_dates!)}, '
                              '${plural(_dates!.nights, 'night')}',
                    style: context.text.titleSmall,
                  ),
                ),
                if (_dates != null)
                  IconButton(
                    tooltip: 'Clear dates',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _dates = null),
                    icon: const Icon(Icons.close_rounded),
                  )
                else
                  const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SectionHeader('Who'),
          AppCard(
            child: Row(
              children: [
                Expanded(child: Text('Guests', style: context.text.titleSmall)),
                QuantityStepper(
                  value: _guests,
                  max: 10,
                  onChanged: (v) => setState(() => _guests = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
