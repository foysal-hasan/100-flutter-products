import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/meeting.dart';
import '../widgets/meeting_card.dart';
import '../widgets/ticking.dart';
import 'meeting_form_page.dart';

class MeetingsPage extends StatefulWidget {
  const MeetingsPage({super.key});

  @override
  State<MeetingsPage> createState() => _MeetingsPageState();
}

class _MeetingsPageState extends State<MeetingsPage> {
  bool _showPast = false;

  void _plan() => context.push<void>(const MeetingFormPage());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Meetings')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _plan,
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      icon: const Icon(Icons.auto_awesome_rounded),
      label: const Text('Find a time'),
    ),
    body: Ticking(
      builder: (context, utc) => CollectionView<Meeting>(
        empty: EmptyState(
          icon: Icons.event_available_outlined,
          title: 'No meetings yet',
          message: 'Pick people and find an hour that suits everyone.',
          actionLabel: 'Find a time',
          onAction: _plan,
        ),
        builder: (context, all) {
          DateTime? next(Meeting m) =>
              m.nextStart(catalogCity(m.anchorCityId), utc);
          final upcoming = all.where((m) => next(m) != null).toList()
            ..sort((a, b) => next(a)!.compareTo(next(b)!));
          final past = all.where((m) => next(m) == null).toList()
            ..sort((a, b) => b.startUtc.compareTo(a.startUtc));
          final shown = _showPast ? past : upcoming;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text('Upcoming ${upcoming.length}'),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Past ${past.length}'),
                  ),
                ],
                selected: {_showPast},
                onSelectionChanged: (v) => setState(() => _showPast = v.first),
              ),
              const SizedBox(height: 16),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: _showPast ? 'No past meetings' : 'Nothing coming up',
                  message: _showPast
                      ? 'Finished meetings are kept here.'
                      : 'Your calendar across time zones is clear.',
                ),
              for (final meeting in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MeetingCard(meeting: meeting, utc: utc),
                ),
            ],
          );
        },
      ),
    ),
  );
}
