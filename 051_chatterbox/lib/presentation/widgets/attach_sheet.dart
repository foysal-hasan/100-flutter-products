import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../pages/poll_form_page.dart';
import '../pages/schedule_page.dart';
import 'photo_art.dart';

enum _Kind {
  photo('Photo', Icons.image_outlined),
  place('Place', Icons.place_outlined),
  contact('Contact', Icons.person_outline_rounded),
  poll('Poll', Icons.poll_outlined),
  schedule('Schedule', Icons.schedule_send_outlined);

  const _Kind(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Lets the user attach something to [chatId] or schedule [text]. Returns true
/// when [text] was used up.
Future<bool> showAttachSheet(
  BuildContext context, {
  required String chatId,
  required String text,
}) async {
  final kind = await context.sheet<_Kind>(
    (sheet) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final kind in _Kind.values)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => sheet.pop(kind),
              child: Column(
                spacing: 8,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: sheet.colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(kind.icon, color: sheet.colors.primary),
                  ),
                  Text(kind.label, style: sheet.text.labelMedium),
                ],
              ),
            ),
          ),
      ],
    ),
  );
  if (kind == null || !context.mounted) return false;
  final cubit = context.read<MessengerCubit>();
  switch (kind) {
    case _Kind.poll:
      await context.push<void>(PollFormPage(chatId: chatId));
      return false;
    case _Kind.schedule:
      return await context.push<bool>(
            ScheduleFormPage(chatId: chatId, text: text),
          ) ??
          false;
    case _Kind.photo || _Kind.place || _Kind.contact:
      final attachment = await context.sheet<Attachment>(
        (_) => switch (kind) {
          _Kind.photo => _PhotoPicker(caption: text.trim()),
          _Kind.place => const _PlacePicker(),
          _ => const _ContactPicker(),
        },
      );
      if (attachment == null) return false;
      await cubit.send(chatId, attachment: attachment);
      return kind == _Kind.photo && text.trim().isNotEmpty;
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Demo photo library', style: context.text.titleLarge),
      Text(
        caption.isEmpty ? 'Tap a photo to send it.' : 'Caption: $caption',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 14),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (var i = 0; i < libraryPhotos; i++)
            InkWell(
              onTap: () => context.pop(
                Attachment(
                  kind: AttachmentKind.photo,
                  label: caption,
                  ref: '$i',
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: PhotoArt(i, label: 'Photo ${i + 1}'),
              ),
            ),
        ],
      ),
    ],
  );
}

class _PlacePicker extends StatelessWidget {
  const _PlacePicker();

  static const _places = [
    ('Kettle & Crumb', '3 Harbour Row'),
    ('Halden Studio', '14 Mill Lane, 2nd floor'),
    ('North car park', 'Ridge Road trailhead'),
    ('Larkspur Library', '1 Assembly Square'),
    ('Corner Table', '27 Olive Street'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Share a place', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final (name, address) in _places)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.place_outlined),
          title: Text(name),
          subtitle: Text(address),
          onTap: () => context.pop(
            Attachment(kind: AttachmentKind.place, label: name, ref: address),
          ),
        ),
    ],
  );
}

class _ContactPicker extends StatelessWidget {
  const _ContactPicker();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Share a contact', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final c in sortContacts(
        context.read<CollectionCubit<Contact>>().items.where((c) => c.isSaved),
      ))
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Avatar(c.name, size: 40),
          title: Text(c.displayName),
          subtitle: Text('@${c.handle}'),
          onTap: () => context.pop(
            Attachment(kind: AttachmentKind.contact, label: c.name, ref: c.id),
          ),
        ),
    ],
  );
}
