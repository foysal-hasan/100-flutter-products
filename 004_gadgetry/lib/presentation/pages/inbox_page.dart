import 'package:gadgetry/core/core.dart';

import '../../domain/notice.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/store_widgets.dart';
import 'claim_page.dart';
import 'device_page.dart';
import 'gadget_page.dart';
import 'order_detail_page.dart';
import 'trade_in_page.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  NoticeKind? _kind;

  void _open(Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.price => GadgetPage(gadgetId: notice.targetId),
      NoticeKind.order => OrderDetailPage(orderId: notice.targetId),
      NoticeKind.repair => ClaimPage(claimId: notice.targetId),
      NoticeKind.cover => DevicePage(deviceId: notice.targetId),
      NoticeKind.tradeIn => const TradeInPage(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final all = watchInbox(context);
    final read = context.watch<PreferencesCubit>().state.read;
    final shown = _kind == null
        ? all
        : all.where((n) => n.kind == _kind).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: all.any((n) => isUnread(n, read, now))
                ? () => context.read<PreferencesCubit>().markRead(
                    all.map((n) => n.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        children: [
          ChoiceChips<NoticeKind?>(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            values: const [null, ...NoticeKind.values],
            selected: _kind,
            labelOf: (kind) => kind?.label ?? 'All',
            onSelected: (kind) => setState(() => _kind = kind),
          ),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing here',
              actionLabel: _kind == null ? null : 'Show everything',
              onAction: () => setState(() => _kind = null),
            ),
          for (final notice in shown)
            _NoticeTile(
              notice,
              isNew: isUnread(notice, read, now),
              onTap: () => _open(notice),
            ),
        ],
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile(this.notice, {required this.isNew, required this.onTap});

  final Notice notice;
  final bool isNew;
  final VoidCallback onTap;

  static const _icons = {
    NoticeKind.price: Icons.trending_down_rounded,
    NoticeKind.order: Icons.local_shipping_outlined,
    NoticeKind.repair: Icons.build_outlined,
    NoticeKind.cover: Icons.verified_user_outlined,
    NoticeKind.tradeIn: Icons.swap_horiz_rounded,
  };

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Icon(
      _icons[notice.kind],
      color: isNew ? context.colors.primary : context.colors.onSurfaceVariant,
    ),
    title: Text(
      notice.title,
      style: context.text.titleSmall?.copyWith(
        fontWeight: isNew ? FontWeight.w700 : FontWeight.w500,
      ),
    ),
    subtitle: Text(notice.body, style: context.text.bodyMedium),
    trailing: Text(Fmt.ago(notice.at), style: context.text.labelSmall),
  );
}
