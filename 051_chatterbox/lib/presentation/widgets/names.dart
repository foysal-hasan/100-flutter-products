import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../../domain/message.dart';
import '../safety/safety_cubit.dart';

/// Resolves ids to the names shown on this device.
extension PeopleContext on BuildContext {
  Contact? contactOf(String id) => read<CollectionCubit<Contact>>().byId(id);

  String nameOf(String id) =>
      id == me ? 'You' : contactOf(id)?.displayName ?? 'Unknown';

  String titleOf(Conversation chat) =>
      chat.isGroup ? chat.title : nameOf(chat.memberIds.first);

  /// Name other people see for the signed-in user.
  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  String get myFirstName => myName.split(' ').first;

  /// Messages of [chat] that may be shown right now.
  List<Message> visibleIn(Conversation chat) => chat.visible(
    DateTime.now(),
    // A direct chat keeps its history when the person is blocked.
    blocked: chat.isGroup ? read<SafetyCubit>().isBlocked : null,
  );
}

/// `14:05`, `Yesterday`, `Mon` or `3 Dec`.
String shortWhen(DateTime at) {
  final now = DateTime.now();
  if (at.isSameDay(now)) return Fmt.time(at);
  if (at.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
    return 'Yesterday';
  }
  return now.difference(at).inDays < 6
      ? Fmt.pattern('EEE', at)
      : Fmt.dayMonth(at);
}

String presenceOf(Contact contact) {
  if (contact.isOnline) return 'Online';
  final seen = contact.lastSeen;
  return seen == null ? 'Offline' : 'Last seen ${Fmt.ago(seen)}';
}
