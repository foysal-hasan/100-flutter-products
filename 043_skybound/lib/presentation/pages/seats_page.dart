import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/seats.dart';
import '../cubits/draft_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import '../widgets/rows.dart';
import '../widgets/seat_grid.dart';
import 'extras_page.dart';

/// Seats for every passenger on every leg, prefilled from the preference.
class SeatsPage extends StatefulWidget {
  const SeatsPage({super.key});

  @override
  State<SeatsPage> createState() => _SeatsPageState();
}

class _SeatsPageState extends State<SeatsPage> {
  int _leg = 0;
  int _person = 0;
  late final List<List<String>> _seats = _initialSeats();

  List<List<String>> _initialSeats() {
    final draft = context.read<DraftCubit>().draft;
    final count = draft.passengers.where((p) => p.needsSeat).length;
    return [
      for (final (i, (flight, date)) in draft.flights.indexed)
        draft.seats[i].length == count
            ? [...draft.seats[i]]
            : SeatMap.suggest(
                cabin: draft.query.cabin,
                count: count,
                preference: context.read<PreferencesCubit>().state.seat,
                isTaken: (s) => context.isSeatTaken(flight.id, date, s),
              ).toList(),
    ];
  }

  List<Passenger> get _people => context
      .read<DraftCubit>()
      .draft
      .passengers
      .where((p) => p.needsSeat)
      .toList();

  void _select(String seat) {
    final person = _people[_person];
    if (!SeatMap.allows(seat, person.type)) {
      context.toast('Exit rows are for adults only');
      return;
    }
    setState(() {
      final row = _seats[_leg];
      final holder = row.indexOf(seat);
      // Taking a companion's seat swaps the two.
      if (holder >= 0) row[holder] = row[_person];
      row[_person] = seat;
      if (_person < _people.length - 1) _person++;
    });
  }

  void _next() {
    final flights = context.read<DraftCubit>().draft.flights;
    if (_leg < flights.length - 1) {
      setState(() {
        _leg++;
        _person = 0;
      });
      return;
    }
    context.read<DraftCubit>().change(
      (d) => d.copyWith(seats: [..._seats, if (_seats.length < 2) const []]),
    );
    context.push<void>(const ExtrasPage());
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<DraftCubit>().state;
    if (draft == null) return const Scaffold();
    final people = _people;
    final (flight, date) = draft.flights[_leg];
    final seats = _seats[_leg];
    final cost = _seats
        .expand((s) => s)
        .fold(0, (sum, s) => sum + SeatMap.surcharge(s, family: draft.family));
    return Scaffold(
      appBar: AppBar(title: Text('Seats, ${flight.from} to ${flight.to}')),
      bottomNavigationBar: StepBar(
        label: 'Seats',
        value: cost == 0 ? 'Included' : '+${dollars(cost)}',
        action: _leg < draft.flights.length - 1 ? 'Next flight' : 'Extras',
        onPressed: seats.length == people.length ? _next : null,
      ),
      body: seats.isEmpty
          ? const EmptyState(
              icon: Icons.airline_seat_recline_normal_rounded,
              title: 'This cabin is full',
              message: 'Go back and choose another flight or cabin.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final (i, p) in people.indexed)
                        ChoiceChip(
                          selected: i == _person,
                          label: Text(
                            '${p.name.split(' ').first}  ${seats[i]}',
                            style: TextStyle(
                              color: i == _person
                                  ? context.colors.onPrimary
                                  : context.colors.onSurface,
                            ),
                          ),
                          onSelected: (_) => setState(() => _person = i),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SeatLegend(family: draft.family),
                const SizedBox(height: 14),
                Center(
                  child: SeatGrid(
                    cabin: draft.query.cabin,
                    isTaken: (s) => context.isSeatTaken(flight.id, date, s),
                    labelOf: (s) {
                      final i = seats.indexOf(s);
                      return i < 0 ? null : initialsOf(people[i].name);
                    },
                    onSelected: _select,
                  ),
                ),
              ],
            ),
    );
  }
}

String initialsOf(String name) => name
    .split(' ')
    .where((w) => w.isNotEmpty)
    .take(2)
    .map((w) => w.characters.first)
    .join();
