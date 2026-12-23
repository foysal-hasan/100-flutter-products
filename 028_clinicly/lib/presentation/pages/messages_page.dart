import 'package:clinicly/core/core.dart';

import '../../domain/record.dart';
import '../widgets/care_context.dart';
import '../widgets/portrait.dart';
import 'chat_page.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Messages')),
    body: CollectionView<CareMessage>(
      empty: const EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No messages',
        message: 'Write to a doctor from their profile after booking.',
      ),
      builder: (context, all) {
        final sorted = [...all]..sort((a, b) => b.at.compareTo(a.at));
        final latest = <String, CareMessage>{};
        for (final message in sorted) {
          latest.putIfAbsent(message.doctorId, () => message);
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          itemCount: latest.length,
          separatorBuilder: (_, _) => const Divider(indent: 84),
          itemBuilder: (context, i) => _ThreadTile(
            message: latest.values.elementAt(i),
            unread: all
                .where(
                  (m) =>
                      m.doctorId == latest.values.elementAt(i).doctorId &&
                      !m.isRead,
                )
                .length,
          ),
        );
      },
    ),
  );
}

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({required this.message, required this.unread});

  final CareMessage message;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final doctor = context.doctor(message.doctorId);
    if (doctor == null) return const SizedBox();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      leading: Portrait(doctor: doctor, size: 56),
      title: Text(
        doctor.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleMedium,
      ),
      subtitle: Text(
        message.isMine ? 'You: ${message.text}' : message.text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: unread > 0 ? context.text.titleSmall : null,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          Text(Fmt.ago(message.at), style: context.text.labelSmall),
          if (unread > 0)
            Badge.count(count: unread, backgroundColor: context.colors.primary),
        ],
      ),
      onTap: () => context.push<void>(ChatPage(doctorId: doctor.id)),
    );
  }
}
