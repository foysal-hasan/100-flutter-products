import 'package:meetly/core/core.dart';

import '../../domain/follow_ups.dart';
import '../../domain/person.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import '../widgets/person_form.dart';
import 'person_page.dart';

/// Colleagues with their open and overdue actions.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('People')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_person',
      onPressed: () => context.sheet<void>((_) => const PersonForm()),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text('Person'),
    ),
    body: CollectionView<Person>(
      empty: const EmptyState(
        icon: Icons.group_outlined,
        title: 'Nobody here yet',
        message: 'Add the people you meet with.',
      ),
      builder: (context, people) {
        final now = DateTime.now();
        final actions = followUps(context.watchMeetings());
        final shown =
            people
                .where(
                  (p) => '${p.name} ${p.role}'.toLowerCase().contains(_query),
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SearchField(
              hint: 'Search people',
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              const EmptyState(
                icon: Icons.person_search_rounded,
                title: 'Nobody found',
              )
            else
              ListCard(
                children: [
                  for (final p in shown)
                    _PersonTile(
                      person: p,
                      actions: actions
                          .where(
                            (f) => f.action.ownerId == p.id && !f.action.done,
                          )
                          .toList(),
                      now: now,
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.actions,
    required this.now,
  });

  final Person person;
  final List<FollowUp> actions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final overdue = actions.where((f) => f.action.isOverdue(now)).length;
    return ListTile(
      leading: Avatar(person.name, size: 42),
      title: Text(person.name),
      subtitle: Text(person.role),
      trailing: actions.isEmpty
          ? const Icon(Icons.chevron_right_rounded)
          : Pill(
              overdue > 0 ? '$overdue overdue' : '${actions.length} open',
              color: overdue > 0 ? context.colors.error : null,
            ),
      onTap: () => context.push<void>(PersonPage(personId: person.id)),
    );
  }
}
