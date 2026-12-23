import 'package:chatterbox/core/core.dart';

import '../../domain/inbox.dart';
import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/names.dart';
import '../widgets/photo_art.dart';
import 'contact_page.dart';
import 'conversation_page.dart';
import 'photo_page.dart';

/// Photos, places and contacts sent in one chat.
class SharedMediaPage extends StatelessWidget {
  const SharedMediaPage({super.key, required this.chatId});

  final String chatId;

  @override
  Widget build(BuildContext context) {
    final chat = context.select((MessengerCubit c) => c.byId(chatId));
    final hits = searchMessages(
      [?chat],
      now: DateTime.now(),
      blocked: context.watch<SafetyCubit>().isBlocked,
    ).where((h) => h.message.attachment != null).toList();
    final photos = hits
        .where((h) => h.message.attachment!.kind == AttachmentKind.photo)
        .toList();
    final rest = hits
        .where((h) => h.message.attachment!.kind != AttachmentKind.photo)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Photos and places')),
      body: hits.isEmpty
          ? const EmptyState(
              icon: Icons.photo_library_outlined,
              title: 'Nothing shared yet',
              message: 'Photos, places and contacts from this chat land here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                if (photos.isNotEmpty)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [for (final hit in photos) _PhotoTile(hit)],
                  ),
                if (rest.isNotEmpty) const SectionHeader('Places and contacts'),
                for (final hit in rest) _ItemTile(hit),
              ],
            ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile(this.hit);

  final MessageHit hit;

  @override
  Widget build(BuildContext context) {
    final file = hit.message.attachment!;
    return InkWell(
      onTap: () => context.push<void>(PhotoPage(attachment: file)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: PhotoArt(int.tryParse(file.ref) ?? 0, label: file.label),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile(this.hit);

  final MessageHit hit;

  @override
  Widget build(BuildContext context) {
    final file = hit.message.attachment!;
    final isContact = file.kind == AttachmentKind.contact;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        isContact ? Icons.person_outline_rounded : Icons.place_outlined,
        color: context.colors.primary,
      ),
      title: Text(file.label),
      subtitle: Text(
        '${isContact ? 'Contact' : file.ref}\n'
        '${context.nameOf(hit.message.authorId)}, '
        '${shortWhen(hit.message.sentAt)}',
      ),
      isThreeLine: true,
      onTap: () => context.push<void>(
        isContact
            ? ContactPage(id: file.ref)
            : ConversationPage(id: hit.chat.id, focusMessageId: hit.message.id),
      ),
    );
  }
}
