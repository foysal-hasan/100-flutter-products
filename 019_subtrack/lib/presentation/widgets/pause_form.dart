import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/subscription.dart';
import '../tracker.dart';
import 'kit.dart';

/// Pauses for a number of months or until further notice.
class PauseForm extends StatefulWidget {
  const PauseForm({super.key, required this.subscription});

  final Subscription subscription;

  @override
  State<PauseForm> createState() => _PauseFormState();
}

class _PauseFormState extends State<PauseForm> {
  int? _months = 1;

  void _pause() {
    final s = widget.subscription;
    final now = DateTime.now().dateOnly;
    final cubit = context.store<Subscription>();
    final months = _months;
    cubit.update(
      s.pause(
        now,
        until: months == null
            ? null
            : DateTime(now.year, now.month + months, now.day),
      ),
    );
    context
      ..pop<void>()
      ..undoable('${s.name} paused', () => cubit.update(s));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.subscription;
    final now = DateTime.now().dateOnly;
    final months = _months;
    final avoided = months == null
        ? null
        : sumMoney(
            s
                .chargesBetween(
                  now,
                  DateTime(now.year, now.month + months, now.day - 1),
                )
                .map(s.priceOn),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Pause ${s.name}', style: context.text.headlineSmall),
        ChoiceChips<int?>(
          values: const [1, 2, 3, 6, null],
          selected: _months,
          labelOf: (m) => switch (m) {
            null => 'Until I resume',
            1 => '1 month',
            _ => '$m months',
          },
          onSelected: (m) => setState(() => _months = m),
        ),
        Notice(
          avoided == null
              ? 'No charges are counted until you resume'
              : avoided > 0
              ? 'Skips ${context.money(avoided)} of charges'
              : 'No charge falls into this pause',
          icon: Icons.pause_circle_outline_rounded,
        ),
        Text(
          'Pause it with the provider too. SubTrack cannot do that for you.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        FilledButton(onPressed: _pause, child: const Text('Pause now')),
      ],
    );
  }
}
