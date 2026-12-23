import 'package:kidscount/core/core.dart';

import '../../domain/session.dart';
import '../family_context.dart';
import 'star_row.dart';

/// One finished game in the parents' lists.
class GameTile extends StatelessWidget {
  const GameTile({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    return ListTile(
      leading: Icon(skillIcon(s.skill), color: skillColor(s.skill)),
      title: Text('${s.correct} of ${s.total} at the first try'),
      subtitle: Text(
        '${Fmt.weekday(s.playedAt)}, ${Fmt.clock(Duration(seconds: s.seconds))} min${s.levelId == null ? ', practice' : ''}',
      ),
      trailing: StarRow(s.stars, size: 18),
    );
  }
}
