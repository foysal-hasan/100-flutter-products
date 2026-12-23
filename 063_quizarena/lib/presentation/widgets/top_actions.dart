import 'package:quizarena/core/core.dart';

import '../arena_context.dart';
import '../pages/inbox_page.dart';
import '../pages/shop_page.dart';

/// Coins and inbox, shown on every tab.
class TopActions extends StatelessWidget {
  const TopActions({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watchPlayer;
    final unread = context.watchNotices
        .where((n) => !player.readNotices.contains(n.id))
        .length;
    return Row(
      children: [
        Tooltip(
          message: 'Shop',
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push<void>(const ShopPage()),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                spacing: 5,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFEAB308),
                    size: 22,
                  ),
                  Text('${player.coins}', style: context.text.titleSmall),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Inbox',
          onPressed: () => context.push<void>(const InboxPage()),
          icon: Badge.count(
            count: unread,
            isLabelVisible: unread > 0,
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
      ],
    );
  }
}
