import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/people_page.dart';
import 'med_context.dart';

/// App-bar title that switches between family members.
class PersonSwitcher extends StatelessWidget {
  const PersonSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.prefs.personId;
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: () => context.sheet<void>((_) => const _PersonSheet()),
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PersonAvatar(personId: id, size: 38),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                context.personName(id),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.expand_more_rounded),
          ],
        ),
      ),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.personId, this.size = 44});

  final String personId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final person = context.people.where((p) => p.id == personId).firstOrNull;
    return Avatar(
      context.personName(personId),
      size: size,
      color: person == null ? null : Color(person.color),
    );
  }
}

class _PersonSheet extends StatelessWidget {
  const _PersonSheet();

  @override
  Widget build(BuildContext context) {
    final selected = context.prefs.personId;
    final medications = context.medications;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Whose medication?', style: context.text.headlineSmall),
        const SizedBox(height: 12),
        for (final Person person in context.people)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: PersonAvatar(personId: person.id),
            title: Text(context.personName(person.id)),
            subtitle: Text(
              '${person.relation}, ${medications.where((m) => m.personId == person.id).length} medications',
            ),
            trailing: person.id == selected
                ? Icon(
                    Icons.check_circle_rounded,
                    color: context.colors.primary,
                  )
                : null,
            onTap: () {
              context.read<PrefsCubit>().selectPerson(person.id);
              context.pop<void>();
            },
          ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => context
            ..pop<void>()
            ..push<void>(const PeoplePage()),
          icon: const Icon(Icons.group_outlined),
          label: const Text('Manage people'),
        ),
      ],
    );
  }
}
