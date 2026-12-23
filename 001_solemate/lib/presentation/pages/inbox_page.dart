import 'package:solemate/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/order.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/inbox_button.dart';
import 'drop_page.dart';
import 'order_detail_page.dart';
import 'sneaker_page.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  NoticeKind? _kind;

  void _open(Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    switch (notice.kind) {
      case NoticeKind.drop:
        context.push<void>(DropPage(dropId: notice.targetId));
      case NoticeKind.size || NoticeKind.price:
        context.push<void>(SneakerPage(shoeId: notice.targetId));
      case NoticeKind.order:
        if (context.read<CollectionCubit<Order>>().byId(notice.targetId) !=
            null) {
          context.push<void>(OrderDetailPage(orderId: notice.targetId));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = watchInbox(context);
    final preferences = context.watch<PreferencesCubit>().state;
    final now = DateTime.now();
    final shown = _kind == null
        ? all
        : all.where((n) => n.kind == _kind).toList();
    final hasUnread = all.any((n) => preferences.isUnread(n, now));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead(
                    all.map((n) => n.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoiceChips<NoticeKind?>(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            values: const [null, ...NoticeKind.values],
            selected: _kind,
            labelOf: (kind) => kind?.label ?? 'All',
            onSelected: (kind) => setState(() => _kind = kind),
          ),
          Expanded(
            child: shown.isEmpty
                ? EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'Nothing here',
                    message:
                        'Drop results, restocks, markdowns and order updates '
                        'arrive in this list.',
                    actionLabel: _kind == null ? null : 'Show everything',
                    onAction: () => setState(() => _kind = null),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) =>
                        const Divider(indent: 70, endIndent: 8),
                    itemBuilder: (context, index) => _NoticeTile(
                      shown[index],
                      isUnread: preferences.isUnread(shown[index], now),
                      onTap: () => _open(shown[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile(this.notice, {required this.isUnread, required this.onTap});

  final Notice notice;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (notice.kind) {
      NoticeKind.drop => (
        Icons.confirmation_number_outlined,
        context.colors.primary,
      ),
      NoticeKind.size => (Icons.straighten_rounded, const Color(0xFF0E9594)),
      NoticeKind.price => (Icons.sell_outlined, const Color(0xFFB7791F)),
      NoticeKind.order => (
        Icons.local_shipping_outlined,
        context.colors.onSurfaceVariant,
      ),
    };
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        notice.title,
        style: context.text.titleSmall?.copyWith(
          fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: Text(notice.body, style: context.text.bodySmall),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          Text(Fmt.ago(notice.at), style: context.text.labelSmall),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isUnread ? context.colors.primary : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}
