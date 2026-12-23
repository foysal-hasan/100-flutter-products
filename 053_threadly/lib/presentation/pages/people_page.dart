import 'package:threadly/core/core.dart';

import '../../domain/writer.dart';
import '../safety/safety_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/writer_tile.dart';

/// Followers of, or people followed by, the signed-in user.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key, required this.showsFollowers});

  final bool showsFollowers;

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    final people = context
        .watch<WritersCubit>()
        .items
        .where(
          (w) =>
              w.id != me &&
              !safety.isBlocked(w.id) &&
              w.matches(_query) &&
              (widget.showsFollowers ? w.followsMeSince != null : w.isFollowed),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.showsFollowers ? 'Followers' : 'Following'),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              hint: 'Name or username',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (people.isEmpty)
            const EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'Nobody here',
            ),
          for (final person in people) WriterTile(person),
          if (widget.showsFollowers && people.isNotEmpty)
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
