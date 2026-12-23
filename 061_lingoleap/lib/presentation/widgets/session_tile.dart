import 'package:lingoleap/core/core.dart';

import '../../domain/session.dart';
import '../pages/session_detail_page.dart';

(IconData, Color) sessionStyle(SessionKind kind) => switch (kind) {
  SessionKind.lesson => (Icons.school_rounded, const Color(0xFF22A852)),
  SessionKind.practice => (
    Icons.fitness_center_rounded,
    const Color(0xFF3B82F6),
  ),
  SessionKind.checkpoint => (
    Icons.emoji_events_rounded,
    const Color(0xFFE08E00),
  ),
  SessionKind.story => (Icons.auto_stories_rounded, const Color(0xFF9A6BFF)),
};

class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.record});

  final SessionRecord record;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = sessionStyle(record.kind);
    return ListTile(
      onTap: () => context.push<void>(SessionDetailPage(recordId: record.id)),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(record.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${record.kind.label}, ${Fmt.time(record.at)}, '
        '${record.isPerfect ? 'no mistakes' : Fmt.percent(record.accuracy)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '+${record.xp} XP',
        style: context.text.labelLarge?.copyWith(color: context.colors.primary),
      ),
    );
  }
}
