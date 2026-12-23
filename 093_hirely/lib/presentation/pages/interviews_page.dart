import 'package:hirely/core/core.dart';

import '../../domain/interview.dart';
import '../widgets/interview_card.dart';

class InterviewsPage extends StatelessWidget {
  const InterviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final all = context.watch<CollectionCubit<Interview>>().items;
    final upcoming = all.where((i) => !i.isPast(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final past = all.where((i) => i.isPast(now)).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    return Scaffold(
      appBar: AppBar(title: const Text('Interviews')),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.event_outlined,
              title: 'No interviews yet',
              message: 'Add one from an application.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                for (final (title, items) in [
                  ('Upcoming', upcoming),
                  ('Past', past),
                ])
                  if (items.isNotEmpty) ...[
                    SectionHeader(
                      title,
                      padding: const EdgeInsets.only(top: 12, bottom: 12),
                    ),
                    for (final i in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InterviewCard(i),
                      ),
                  ],
              ],
            ),
    );
  }
}
