import 'package:propertypro/core/core.dart';

import '../../domain/notices.dart';
import '../cubits/prefs_cubit.dart';
import '../market_scope.dart';
import '../widgets/tone.dart';
import 'home_page.dart';
import 'offer_page.dart';
import 'viewing_page.dart';

class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});

  void _open(BuildContext context, Notice n) {
    context.read<PrefsCubit>().markSeen([n.id]);
    context.push<void>(switch (n.kind) {
      NoticeKind.priceDrop ||
      NoticeKind.match => HomeDetailPage(id: n.targetId),
      NoticeKind.offer => OfferPage(id: n.targetId),
      NoticeKind.viewing || NoticeKind.feedback => ViewingPage(id: n.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final notices = market.notices;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Updates'),
        actions: [
          TextButton(
            onPressed: market.unseenNotices == 0
                ? null
                : () => context.read<PrefsCubit>().markSeen(
                    notices.map((n) => n.id),
                  ),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing new',
              message:
                  'Price drops, new matches and answers to offers appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, i) {
                final n = notices[i];
                final color = context.tone(n.kind.color);
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.14),
                    child: Icon(n.kind.icon, color: color, size: 21),
                  ),
                  title: Text(n.title, style: context.text.titleSmall),
                  subtitle: Text('${n.body}\n${Fmt.ago(n.at)}'),
                  isThreeLine: true,
                  trailing: market.prefs.seen.contains(n.id)
                      ? null
                      : Badge(
                          backgroundColor: context.colors.primary,
                          smallSize: 9,
                        ),
                  onTap: () => _open(context, n),
                );
              },
            ),
    );
  }
}
