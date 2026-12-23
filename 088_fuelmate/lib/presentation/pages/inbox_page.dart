import 'package:fuelmate/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import '../widgets/service_label.dart';
import 'record_form_page.dart';
import 'vehicle_page.dart';

/// Notices of every vehicle, urgent first.
List<Notice> _noticesOf(BuildContext context) {
  final prefs = context.prefs;
  final all = [
    for (final vehicle in context.watch<CollectionCubit<Vehicle>>().items)
      ...context.watchView(vehicle).notices(prefs),
  ];
  return [...all.where((n) => n.isUrgent), ...all.where((n) => !n.isUrgent)];
}

/// App-bar bell with the number of unread notices.
class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.prefs.readNotices;
    final unread = _noticesOf(
      context,
    ).where((n) => !read.contains(n.id)).length;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: IconButton(
        tooltip: 'Alerts',
        onPressed: () => context.push<void>(const InboxPage()),
        icon: Badge.count(
          count: unread,
          isLabelVisible: unread > 0,
          child: const Icon(Icons.notifications_none_rounded),
        ),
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
        title: const Text('Alerts'),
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
              icon: Icons.verified_outlined,
              title: 'Nothing needs you',
              message: 'Service, documents and budget warnings appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 74),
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
    context.push<void>(
      notice.status == null
          ? VehiclePage(vehicleId: notice.vehicle.id)
          : RecordFormPage(
              vehicleId: notice.vehicle.id,
              task: notice.status!.task,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final document = notice.document;
    final detail = switch (notice.kind) {
      NoticeKind.service => serviceLabel(notice.status!, prefs.units),
      NoticeKind.document => 'Valid until ${Fmt.date(document!.expiresOn)}',
      NoticeKind.budget =>
        '${prefs.money(notice.spentCents)} of '
            '${prefs.money(prefs.budgetCents ?? 0)} spent this month',
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: IconBadge(
        icon: switch (notice.kind) {
          NoticeKind.service => Icons.build_rounded,
          NoticeKind.document => Icons.description_rounded,
          NoticeKind.budget => Icons.savings_rounded,
        },
        color: notice.isUrgent ? context.colors.error : warnColor,
      ),
      title: Text(
        notice.title,
        style: TextStyle(fontWeight: isUnread ? FontWeight.w700 : null),
      ),
      subtitle: Text('${notice.vehicle.name}. $detail'),
      trailing: isUnread
          ? Badge(backgroundColor: context.colors.primary, smallSize: 9)
          : null,
      onTap: () => _open(context),
    );
  }
}
