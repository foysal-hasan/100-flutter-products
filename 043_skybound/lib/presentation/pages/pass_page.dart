import 'package:flutter/services.dart';
import 'package:skybound/core/core.dart';

import '../flyer_context.dart';
import '../widgets/boarding_pass.dart';

/// Boarding passes of everyone on one leg.
class PassPage extends StatefulWidget {
  const PassPage({super.key, required this.bookingId, required this.leg});

  final String bookingId;
  final int leg;

  @override
  State<PassPage> createState() => _PassPageState();
}

class _PassPageState extends State<PassPage> {
  int _person = 0;

  @override
  Widget build(BuildContext context) {
    final booking = context.watchBooking(widget.bookingId);
    final flight = booking == null
        ? null
        : context.watchFlight(booking.legs[widget.leg].flightId);
    if (booking == null || flight == null) return const Scaffold();
    final leg = booking.legs[widget.leg];
    final person = booking.passengers[_person];
    final seatIndex = booking.seated.indexOf(person);
    final seat = seatIndex < 0
        ? 'Lap'
        : seatIndex < leg.seats.length
        ? leg.seats[seatIndex]
        : 'Desk';
    return Scaffold(
      backgroundColor: const Color(0xFF0B1B4D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(
          'Boarding pass',
          style: context.text.titleLarge?.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy reference',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: booking.id));
              if (context.mounted) context.toast('Reference copied');
            },
            icon: const Icon(Icons.copy_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (booking.passengers.length > 1) ...[
            ChoiceChips<int>(
              values: [for (var i = 0; i < booking.passengers.length; i++) i],
              selected: _person,
              labelOf: (i) => booking.passengers[i].name.split(' ').first,
              onSelected: (i) => setState(() => _person = i),
            ),
            const SizedBox(height: 16),
          ],
          BoardingPass(
            booking: booking,
            date: leg.date,
            flight: flight,
            passenger: person,
            seat: seat,
          ),
          const SizedBox(height: 18),
          Text(
            'Gates close 15 minutes before departure.',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
