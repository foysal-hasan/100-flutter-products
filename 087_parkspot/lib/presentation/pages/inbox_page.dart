import 'package:parkspot/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/notice.dart';
import '../../domain/session.dart';
import '../../domain/wallet.dart';
import '../cubits/prefs_cubit.dart';
import 'booking_page.dart';
import 'parking_page.dart';
import 'garage_page.dart';
import 'wallet_page.dart';

List<Notice> _noticesOf(BuildContext context) => buildNotices(
  now: DateTime.now(),
  sessions: context.watch<CollectionCubit<ParkingSession>>().items,
  bookings: context.watch<CollectionCubit<Booking>>().items,
  passes: context.watch<CollectionCubit<ParkingPass>>().items,
  cards: context.watch<CollectionCubit<PaymentCard>>().items,
  balanceCents: walletBalance(
    context.watch<CollectionCubit<WalletEntry>>().items,
  ),
  remindBefore: Duration(minutes: context.prefs.remindMinutes),
);

/// Bell with the number of unread notices.
class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.prefs.readNotices;
    final unread = _noticesOf(
      context,
    ).where((n) => !read.contains(n.id)).length;
    return IconButton(
      tooltip: 'Updates',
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
    final read = context.prefs.readNotices;
    final notices = _noticesOf(context);
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Updates'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PrefsCubit>().markRead(
                    notices.map((n) => n.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'All quiet',
              message:
                  'Reminders about sessions, bookings, passes and cards '
                  'appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, i) => _NoticeTile(
                notice: notices[i],
                isUnread: !read.contains(notices[i].id),
              ),
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.isUnread});

  final Notice notice;
  final bool isUnread;

  void _open(BuildContext context) {
    context.read<PrefsCubit>().markRead([notice.id]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.booking => BookingPage(bookingId: notice.booking!.id),
      NoticeKind.overdue || NoticeKind.session => const ParkingPage(),
      NoticeKind.pass => const GaragePage(),
      NoticeKind.card || NoticeKind.balance => const WalletPage(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final tone = notice.isUrgent
        ? context.colors.error
        : isUnread
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.13),
        child: Icon(
          switch (notice.kind) {
            NoticeKind.overdue || NoticeKind.session => Icons.timer_outlined,
            NoticeKind.booking => Icons.event_available_rounded,
            NoticeKind.pass => Icons.confirmation_number_outlined,
            NoticeKind.card => Icons.credit_card_rounded,
            NoticeKind.balance => Icons.account_balance_wallet_outlined,
          },
          size: 22,
          color: tone,
        ),
      ),
      title: Text(
        notice.title,
        style: TextStyle(fontWeight: isUnread ? FontWeight.w700 : null),
      ),
      subtitle: Text(notice.body),
      trailing: isUnread ? Badge(backgroundColor: tone, smallSize: 9) : null,
      onTap: () => _open(context),
    );
  }
}
