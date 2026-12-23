import 'package:vaultbank/core/core.dart';

import '../../domain/notice.dart';
import '../bank_context.dart';
import '../cubits/preferences_cubit.dart';
import 'account_page.dart';
import 'card_page.dart';
import 'dispute_page.dart';
import 'schedule_form_page.dart';
import 'transaction_page.dart';
import 'vault_page.dart';

/// App-bar bell with the number of unread notices.
class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watch<ReadNoticesCubit>().state;
    final unread = context
        .watchNotices()
        .where((n) => !read.contains(n.id))
        .length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    final cubit = context.watch<ReadNoticesCubit>();
    final hasUnread = notices.any((n) => !cubit.state.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => cubit.markRead(notices.map((n) => n.id))
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Nothing new',
              message: 'Payments, card alerts and reports appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 56),
              itemBuilder: (context, i) => _NoticeTile(
                notice: notices[i],
                isRead: cubit.state.contains(notices[i].id),
              ),
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.isRead});

  final Notice notice;
  final bool isRead;

  (IconData, Color, String, String) _content(BuildContext context) {
    final money = Fmt.money(notice.amount);
    const green = Color(0xFF1F9D61);
    const amber = Color(0xFFC97B0A);
    final red = context.colors.error;
    final base = context.colors.primary;
    return switch (notice.kind) {
      NoticeKind.paymentFailed => (
        Icons.error_outline_rounded,
        red,
        'Payment to ${notice.subject} failed',
        'There was not enough money for $money.',
      ),
      NoticeKind.paymentSoon => (
        Icons.event_repeat_rounded,
        base,
        '$money leaves soon',
        'Scheduled payment to ${notice.subject}.',
      ),
      NoticeKind.moneyIn => (
        Icons.south_west_rounded,
        green,
        '$money received',
        notice.subject,
      ),
      NoticeKind.largePayment => (
        Icons.north_east_rounded,
        base,
        '$money paid',
        notice.subject,
      ),
      NoticeKind.lowBalance => (
        Icons.account_balance_wallet_outlined,
        amber,
        '${notice.subject} is running low',
        'The balance is $money.',
      ),
      NoticeKind.cardExpiring => (
        Icons.credit_card_rounded,
        amber,
        '${notice.subject} expires soon',
        'Create a new card before it stops working.',
      ),
      NoticeKind.limitNear => (
        Icons.speed_rounded,
        amber,
        '${notice.subject} is close to its limit',
        notice.amount > 0 ? '$money left this month.' : 'The limit is reached.',
      ),
      NoticeKind.disputeOpen => (
        Icons.flag_outlined,
        base,
        'We are reviewing your report',
        notice.subject,
      ),
      NoticeKind.vaultReached => (
        Icons.celebration_outlined,
        green,
        '${notice.subject} is fully saved',
        '$money is waiting in your vault.',
      ),
    };
  }

  void _open(BuildContext context) {
    context.read<ReadNoticesCubit>().markRead([notice.id]);
    final id = notice.targetId;
    final item = context
        .readBank()
        .scheduled
        .where((s) => s.id == id)
        .firstOrNull;
    context.push<void>(switch (notice.kind) {
      NoticeKind.paymentFailed ||
      NoticeKind.paymentSoon => ScheduleFormPage(item: item),
      NoticeKind.moneyIn ||
      NoticeKind.largePayment => TransactionPage(transactionId: id),
      NoticeKind.lowBalance => AccountPage(accountId: id),
      NoticeKind.cardExpiring || NoticeKind.limitNear => CardPage(cardId: id),
      NoticeKind.disputeOpen => DisputePage(transactionId: id),
      NoticeKind.vaultReached => VaultPage(vaultId: id),
    });
  }

  @override
  Widget build(BuildContext context) {
    final (icon, tone, title, body) = _content(context);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: tone.withValues(alpha: 0.13),
              child: Icon(icon, size: 20, color: tone),
            ),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: muted),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  notice.date.isSameDay(DateTime.now())
                      ? 'Today'
                      : Fmt.dayMonth(notice.date),
                  style: muted,
                ),
                if (!isRead)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: CircleAvatar(
                      radius: 4,
                      backgroundColor: context.colors.tertiary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
