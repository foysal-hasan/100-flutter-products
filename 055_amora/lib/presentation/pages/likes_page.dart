import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';
import '../../domain/deck.dart';
import '../../domain/profile.dart';
import '../safety/safety_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/people_view.dart';
import '../widgets/portrait_view.dart';
import '../widgets/swipe_card.dart';
import 'profile_page.dart';

enum _Order {
  newest('Newest'),
  fit('Best fit'),
  nearest('Nearest');

  const _Order(this.label);

  final String label;
}

/// Everyone who liked the user first, for free.
class LikesPage extends StatefulWidget {
  const LikesPage({super.key});

  @override
  State<LikesPage> createState() => _LikesPageState();
}

class _LikesPageState extends State<LikesPage> {
  var _order = _Order.newest;

  @override
  Widget build(BuildContext context) {
    final me = context.watchMe();
    final safety = context.watch<SafetyCubit>();
    int fit(Profile p) => compatibility(me, p)?.score ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Likes you')),
      body: PeopleView(
        builder: (context, all) {
          final people = admirers(all, isBlocked: safety.isBlocked);
          switch (_order) {
            case _Order.newest:
              break;
            case _Order.fit:
              people.sort((a, b) => fit(b).compareTo(fit(a)));
            case _Order.nearest:
              people.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
          }
          if (people.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_outline_rounded,
              title: 'No new likes',
              message: 'A fuller profile gets noticed more.',
              actionLabel: 'Discover people',
              onAction: () => AppShell.goTo(context, 0),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Text(
                'They liked you first. Like them back and you match.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              ChoiceChips<_Order>(
                values: _Order.values,
                selected: _order,
                labelOf: (o) => o.label,
                onSelected: (o) => setState(() => _order = o),
              ),
              const SizedBox(height: 14),
              for (final person in people)
                _AdmirerCard(person, score: compatibility(me, person)?.score),
            ],
          );
        },
      ),
    );
  }
}

class _AdmirerCard extends StatelessWidget {
  const _AdmirerCard(this.person, {required this.score});

  final Profile person;
  final int? score;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(ProfilePage(id: person.id)),
      child: SizedBox(
        height: 158,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 122,
              child: PortraitView(
                person.portrait,
                label: 'Portrait of ${person.firstName}',
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NameLine(person, style: context.text.titleLarge),
                    Text(
                      '${context.distanceOf(person)}  ·  '
                      '${Fmt.ago(person.likedYouAt!)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Text(
                        person.likedYouNote.isEmpty
                            ? person.intention.label
                            : person.likedYouNote,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium,
                      ),
                    ),
                    if (score != null)
                      Text(
                        '$score percent match',
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
