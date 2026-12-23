import 'package:courseway/core/core.dart';

import '../learn_context.dart';
import '../pages/inbox_page.dart';

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watchProfile.readNotices;
    final unread = context.watchNotices
        .where((n) => !read.contains(n.id))
        .length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
