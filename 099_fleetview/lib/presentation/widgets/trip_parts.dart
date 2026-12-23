import 'package:fleetview/core/core.dart';

import '../../domain/geo.dart';
import '../../domain/trip.dart';

class TripStops extends StatelessWidget {
  const TripStops(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    Widget stop(
      String name,
      String label,
      DateTime time, {
      bool last = false,
    }) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Column(
          children: [
            Icon(
              last ? Icons.location_on_rounded : Icons.trip_origin_rounded,
              size: 20,
              color: context.colors.primary,
            ),
            if (!last)
              Container(
                width: 2,
                height: 26,
                color: context.colors.outlineVariant,
              ),
          ],
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.text.titleMedium),
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(Fmt.pattern('EEE HH:mm', time), style: context.text.titleSmall),
      ],
    );
    return Column(
      children: [
        stop(
          place(trip.fromId).name,
          trip.startedAt == null ? 'planned departure' : 'departed',
          trip.startedAt ?? trip.departAt,
        ),
        stop(
          place(trip.toId).name,
          trip.deliveredAt == null ? 'expected arrival' : 'delivered',
          trip.arriveAt,
          last: true,
        ),
      ],
    );
  }
}

class TripProblem extends StatelessWidget {
  const TripProblem(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Icon(Icons.error_outline_rounded, size: 19, color: context.colors.error),
      Expanded(
        child: Text(text, style: TextStyle(color: context.colors.error)),
      ),
    ],
  );
}

class SignForm extends StatefulWidget {
  const SignForm({super.key});

  @override
  State<SignForm> createState() => _SignFormState();
}

class _SignFormState extends State<SignForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('Who received the goods?', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          validator: Validators.required,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) context.pop(_name.text.trim());
          },
          child: const Text('Confirm delivery'),
        ),
      ],
    ),
  );
}
