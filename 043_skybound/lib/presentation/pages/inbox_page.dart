import 'package:skybound/core/core.dart';

import '../../domain/notices.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import 'booking_page.dart';
import 'traveller_form_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    if (notice.kind == NoticeKind.fare) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (notice.travellerId != null) {
      final person = context.read<TravellerCubit>().byId(notice.travellerId!);
      context.push<void>(TravellerFormPage(traveller: person));
      return;
    }
    context.push<void>(BookingPage(bookingId: notice.bookingId!));
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead([
                    for (final n in notices) n.id,
                  ])
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Clear skies',
              message: 'Check-in, delays and fare drops will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _NoticeCard(
                notice: notices[i],
                isRead: read.contains(notices[i].id),
                onTap: () => _open(context, notices[i]),
              ),
            ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.isRead,
    required this.onTap,
  });

  final Notice notice;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (notice.kind) {
      NoticeKind.checkIn => (Icons.how_to_reg_rounded, const Color(0xFF16A34A)),
      NoticeKind.delay => (Icons.schedule_rounded, const Color(0xFFDC2626)),
      NoticeKind.fare => (Icons.trending_down_rounded, const Color(0xFF0E7490)),
      NoticeKind.passport => (Icons.badge_outlined, const Color(0xFFD97706)),
      NoticeKind.upcoming => (
        Icons.flight_takeoff_rounded,
        const Color(0xFF2563EB),
      ),
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.13),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notice.title, style: context.text.titleSmall),
                Text(
                  notice.body,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 4,
            backgroundColor: isRead ? Colors.transparent : color,
          ),
        ],
      ),
    );
  }
}
