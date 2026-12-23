import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/network.dart';
import '../../domain/seats.dart';
import '../../domain/ticket.dart';
import '../widgets/coach_plan.dart';

/// Picks seats in one train and pops with the reservation.
class SeatPage extends StatefulWidget {
  const SeatPage({
    super.key,
    required this.train,
    required this.coach,
    required this.count,
    required this.isTaken,
    this.initial,
  });

  final Train train;
  final CoachClass coach;
  final int count;
  final bool Function(String coach, int seat) isTaken;
  final SeatReservation? initial;

  @override
  State<SeatPage> createState() => _SeatPageState();
}

class _SeatPageState extends State<SeatPage> {
  late String _coach =
      widget.initial?.coach ?? SeatPlan.coachesOf(widget.coach).first;
  late final List<int> _seats = [...?widget.initial?.seats];

  void _toggle(int seat) => setState(() {
    if (_seats.remove(seat)) return;
    // The oldest pick makes room for the new one.
    if (_seats.length == widget.count) _seats.removeAt(0);
    _seats.add(seat);
  });

  @override
  Widget build(BuildContext context) {
    final isComplete = _seats.length == widget.count;
    final sorted = [..._seats]..sort();
    return Scaffold(
      appBar: AppBar(title: Text(widget.train.name)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: isComplete
                ? () => context.pop(SeatReservation(_coach, sorted))
                : null,
            child: Text(
              isComplete
                  ? 'Take ${sorted.join(', ')} in coach $_coach'
                  : 'Pick ${widget.count - _seats.length} more',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<String>(
            values: SeatPlan.coachesOf(widget.coach),
            selected: _coach,
            labelOf: (c) =>
                SeatPlan.isQuiet(c) ? 'Coach $c, quiet' : 'Coach $c',
            onSelected: (c) => setState(() {
              _coach = c;
              _seats.clear();
            }),
          ),
          const SizedBox(height: 18),
          Center(
            child: CoachPlan(
              isTaken: (seat) => widget.isTaken(_coach, seat),
              selected: _seats,
              onSelected: _toggle,
            ),
          ),
        ],
      ),
    );
  }
}
