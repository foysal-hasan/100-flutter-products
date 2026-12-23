import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../safety/safety_cubit.dart';
import '../widgets/creator_tile.dart';
import '../widgets/lookups.dart';

enum PeopleKind {
  followers('Followers', 'Nobody follows you yet'),
  following('Following', 'You do not follow anyone yet'),
  closeFriends('Close friends', 'Follow someone to add them');

  const PeopleKind(this.title, this.empty);

  final String title;
  final String empty;
}

/// Followers, people followed, or the close-friends editor.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key, required this.kind});

  final PeopleKind kind;

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CreatorsCubit>();
    final safety = context.watch<SafetyCubit>();
    final people = cubit.items
        .where(
          (c) =>
              c.id != me &&
              !safety.isBlocked(c.id) &&
              c.matches(_query) &&
              switch (widget.kind) {
                PeopleKind.followers => c.followsMeSince != null,
                PeopleKind.following => c.follow != FollowState.none,
                PeopleKind.closeFriends => c.isFollowed,
              },
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.kind.title)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              hint: 'Name or username',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (widget.kind == PeopleKind.closeFriends)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'They see what you share with close friends. Nobody is told '
                'when you change this list.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          if (people.isEmpty)
            EmptyState(
              icon: Icons.people_outline_rounded,
              title: _query.isEmpty ? widget.kind.empty : 'Nobody found',
            ),
          for (final person in people)
            CreatorTile(
              person,
              trailing: widget.kind == PeopleKind.closeFriends
                  ? Switch(
                      value: person.isCloseFriend,
                      onChanged: (_) =>
                          cubit.update(person.toggleCloseFriend()),
                    )
                  : null,
            ),
          if (widget.kind == PeopleKind.followers && people.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Only recent followers are listed by name.',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
