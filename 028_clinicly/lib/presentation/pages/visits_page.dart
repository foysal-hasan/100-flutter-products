import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../widgets/care_context.dart';
import '../widgets/visit_card.dart';

class VisitsPage extends StatefulWidget {
  const VisitsPage({super.key});

  @override
  State<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends State<VisitsPage> {
  VisitStatus _status = VisitStatus.upcoming;

  /// Shown patient, or null for everyone.
  String? _patientId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Visits')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<VisitStatus>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: VisitStatus.upcoming,
                  label: Text('Upcoming'),
                ),
                ButtonSegment(
                  value: VisitStatus.completed,
                  label: Text('Past'),
                ),
                ButtonSegment(
                  value: VisitStatus.cancelled,
                  label: Text('Cancelled'),
                ),
              ],
              selected: {_status},
              onSelectionChanged: (value) =>
                  setState(() => _status = value.first),
            ),
          ),
        ),
        ChoiceChips<String?>(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          values: [null, for (final p in context.patients) p.id],
          selected: _patientId,
          labelOf: (id) => id == null ? 'Everyone' : context.patientName(id),
          onSelected: (id) => setState(() => _patientId = id),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: CollectionView<Appointment>(
            builder: (context, all) {
              final now = DateTime.now();
              final visits =
                  all
                      .where(
                        (a) =>
                            a.statusAt(now) == _status &&
                            (_patientId == null || a.patientId == _patientId),
                      )
                      .toList()
                    ..sort(
                      (a, b) => _status == VisitStatus.upcoming
                          ? a.start.compareTo(b.start)
                          : b.start.compareTo(a.start),
                    );
              if (visits.isEmpty) {
                return EmptyState(
                  icon: Icons.event_note_rounded,
                  title: 'No ${_status.label.toLowerCase()} visits',
                  message: _patientId == null
                      ? 'Bookings appear here.'
                      : 'Nothing for ${context.patientName(_patientId!)}.',
                  actionLabel: _patientId == null
                      ? 'Find a doctor'
                      : 'Show everyone',
                  onAction: () => _patientId == null
                      ? AppShell.goTo(context, 1)
                      : setState(() => _patientId = null),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                itemCount: visits.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) => VisitCard(visit: visits[i]),
              );
            },
          ),
        ),
      ],
    ),
  );
}
