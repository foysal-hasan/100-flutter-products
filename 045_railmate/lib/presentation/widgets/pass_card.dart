import 'package:railmate/core/core.dart';

import '../../domain/pass.dart';
import '../../domain/ticket.dart';
import '../pages/pass_form_page.dart';
import '../rail_context.dart';

/// Season pass with its remaining days and how much it has saved.
class PassCard extends StatelessWidget {
  const PassCard(this.pass, {super.key});

  final RailPass pass;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final left = pass.daysLeft(now);
    final hasStarted = pass.isValidOn(now);
    final trips = context
        .watch<TicketCubit>()
        .items
        .where((RailTicket t) => t.passId == pass.id && !t.isRefunded)
        .length;
    const white = Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [context.colors.primary, const Color(0xFF5F0F0F)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${pass.kind.days}-day pass',
                    style: context.text.titleMedium?.copyWith(color: white),
                  ),
                ),
                const Icon(Icons.contactless_rounded, color: white),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              context.stationName(pass.from),
              style: context.text.titleLarge?.copyWith(color: white),
            ),
            const Icon(Icons.swap_vert_rounded, color: white, size: 20),
            Text(
              context.stationName(pass.to),
              style: context.text.titleLarge?.copyWith(color: white),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: hasStarted ? 1 - (left + 1) / pass.kind.days : 0,
              minHeight: 6,
              color: white,
              backgroundColor: Colors.white30,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hasStarted
                        ? left == 0
                              ? 'Last day today'
                              : '${plural(left, 'day')} left, until '
                                    '${Fmt.dayMonth(pass.end)}'
                        : 'Starts ${Fmt.dayMonth(pass.start)}',
                    style: context.text.bodyMedium?.copyWith(color: white),
                  ),
                ),
                if (trips > 0)
                  Text(
                    plural(trips, 'trip'),
                    style: context.text.bodyMedium?.copyWith(color: white),
                  ),
              ],
            ),
            if (hasStarted && left <= 7) ...[
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: white,
                  foregroundColor: const Color(0xFF7F1212),
                ),
                onPressed: () => context.push<void>(PassFormPage(renew: pass)),
                child: const Text('Renew'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
