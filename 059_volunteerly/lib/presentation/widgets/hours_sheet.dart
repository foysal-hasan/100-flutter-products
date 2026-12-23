import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../field_actions.dart';

/// Confirms the hours of a finished shift, with an optional message.
Future<void> showHoursSheet(
  BuildContext context,
  Commitment commitment, {
  double? hours,
}) async {
  final result = await context.sheet<(double, String)>(
    (_) => _HoursForm(
      commitment: commitment,
      initialHours: hours ?? commitment.hours,
    ),
  );
  if (result == null || !context.mounted) return;
  context.submitHours(commitment, result.$1, message: result.$2);
}

class _HoursForm extends StatefulWidget {
  const _HoursForm({required this.commitment, required this.initialHours});

  final Commitment commitment;
  final double initialHours;

  @override
  State<_HoursForm> createState() => _HoursFormState();
}

class _HoursFormState extends State<_HoursForm> {
  final _message = TextEditingController();
  late double _hours = widget.initialHours;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _change(double by) =>
      setState(() => _hours = (_hours + by).clamp(0.25, 12));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('How long were you there?', style: context.text.headlineSmall),
      const SizedBox(height: Gap.xs),
      Text(
        '${widget.commitment.title}, ${Fmt.weekday(widget.commitment.start)}',
      ),
      const SizedBox(height: Gap.xl),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.outlined(
            tooltip: 'Less',
            onPressed: _hours <= 0.25 ? null : () => _change(-0.25),
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 160,
            child: Column(
              children: [
                Text(hoursText(_hours), style: context.text.displayMedium),
                const Text('hours'),
              ],
            ),
          ),
          IconButton.outlined(
            tooltip: 'More',
            onPressed: () => _change(0.25),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      const SizedBox(height: Gap.xl),
      TextField(
        controller: _message,
        maxLength: 140,
        minLines: 1,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'What will you remember? (optional)',
        ),
      ),
      const SizedBox(height: Gap.sm),
      Text(
        '${widget.commitment.group} has 48 hours to check this. After that it counts for your certificate.',
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(
        onPressed: () => context.pop((_hours, _message.text.trim())),
        child: const Text('Hand in hours'),
      ),
    ],
  );
}
