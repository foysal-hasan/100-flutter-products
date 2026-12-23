import 'package:stayza/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/listing.dart';
import '../stay_context.dart';
import '../widgets/month_grid.dart';

/// Picks check-in and check-out. With a [listing], taken nights are blocked and
/// its rules apply. Pops with a [DateSpan].
class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    this.initial,
    this.listing,
    this.ignoreBooking,
    this.title = 'Choose your dates',
  });

  final DateSpan? initial;
  final Listing? listing;

  /// The stay being moved; its own nights count as free.
  final String? ignoreBooking;
  final String title;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime? _from = widget.initial?.from;
  late DateTime? _to = widget.initial?.to;
  late final List<DateSpan> _taken = widget.listing == null
      ? const []
      : takenSpans(
          widget.listing!,
          context.read<BookingCubit>().items,
          ignore: widget.ignoreBooking,
        );

  void _select(DateTime day) => setState(() {
    if (_from == null || _to != null || !day.isAfter(_from!)) {
      _from = day;
      _to = null;
    } else {
      _to = day;
    }
  });

  /// Nights that start on [day] are unavailable. While choosing check-out, the
  /// first taken day still works as a departure day.
  bool _isBlocked(DateTime day) {
    if (day.isBefore(DateTime.now().dateOnly)) return true;
    final isTaken = _taken.any((s) => s.containsNight(day));
    if (!isTaken) return false;
    final choosesDeparture =
        _from != null && _to == null && day.isAfter(_from!);
    return !(choosesDeparture && isFree(_taken, DateSpan(_from!, day)));
  }

  String? get _problem {
    if (_from == null || _to == null) return null;
    final stay = DateSpan(_from!, _to!);
    final listing = widget.listing;
    return listing == null
        ? null
        : stayProblem(listing, _taken, stay, now: DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isComplete = _from != null && _to != null;
    final minNights = widget.listing?.minNights ?? 1;
    final hint = _from == null
        ? 'Pick your check-in day'
        : _to == null
        ? 'Now pick check-out'
        : _problem ??
              '${spanLabel(DateSpan(_from!, _to!))}, '
                  '${plural(DateSpan(_from!, _to!).nights, 'night')}';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          TextButton(
            onPressed: _from == null
                ? null
                : () => setState(() => _from = _to = null),
            child: const Text('Clear'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hint,
                  style: context.text.titleSmall?.copyWith(
                    color: _problem == null ? null : context.colors.error,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: isComplete && _problem == null
                    ? () => context.pop(DateSpan(_from!, _to!))
                    : null,
                child: const Text('Use dates'),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (minNights > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Pill('$minNights nights minimum'),
            ),
          const WeekdayRow(),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: 12,
              itemBuilder: (context, i) => MonthGrid(
                month: DateTime(now.year, now.month + i),
                from: _from,
                to: _to,
                isBlocked: _isBlocked,
                onSelected: _select,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
