import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/person_page.dart';
import 'common.dart';

/// Teammate with local time and availability at [utc].
class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.utc,
    this.isLink = true,
  });

  final Person person;
  final DateTime utc;
  final bool isLink;

  @override
  Widget build(BuildContext context) {
    final city = catalogCity(person.cityId);
    final availability = person.availabilityAt(city, utc);
    final local = city.timeAt(utc);
    return InkWell(
      onTap: isLink
          ? () => context.push<void>(PersonPage(personId: person.id))
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Avatar(person.name),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: availabilityColor(availability),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.surfaceContainerLow,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${person.role}, ${city.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  context.prefs.clock(local),
                  style: context.text.titleMedium,
                ),
                Text(
                  availability.label,
                  style: context.text.labelSmall?.copyWith(
                    color: availabilityColor(availability),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bordered list of teammates.
class PeopleCard extends StatelessWidget {
  const PeopleCard({
    super.key,
    required this.people,
    required this.utc,
    this.isLink = true,
  });

  final List<Person> people;
  final DateTime utc;
  final bool isLink;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, person) in people.indexed) ...[
          if (i > 0) const Divider(indent: 74),
          PersonTile(
            person: person,
            utc: utc,
            isLink: isLink && person.id != 'self',
          ),
        ],
      ],
    ),
  );
}
