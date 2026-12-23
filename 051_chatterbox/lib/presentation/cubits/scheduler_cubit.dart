import 'dart:async';

import 'package:chatterbox/core/core.dart';

import '../../domain/scheduled_message.dart';
import 'messenger_cubit.dart';

/// Holds scheduled messages and hands each to the messenger when it is due.
/// Overdue ones go out as soon as the app is open again.
class SchedulerCubit extends CollectionCubit<ScheduledMessage> {
  SchedulerCubit(super.repository, this._messenger) {
    _changes = stream.listen((_) => _arm());
    _chats = _messenger.stream.listen((_) => _arm());
  }

  final MessengerCubit _messenger;
  late final StreamSubscription<Object> _changes;
  late final StreamSubscription<Object> _chats;
  final Set<String> _sending = {};
  Timer? _timer;

  List<ScheduledMessage> get upcoming =>
      [...items]..sort((a, b) => a.sendAt.compareTo(b.sendAt));

  void _arm() {
    _timer?.cancel();
    if (isClosed || _messenger.state.status != LoadStatus.ready) return;
    final next = upcoming.where((s) => !_sending.contains(s.id)).firstOrNull;
    if (next == null) return;
    final wait = next.sendAt.difference(DateTime.now());
    // Timers beyond a day are re-armed so that very long waits stay accurate.
    final capped = wait > const Duration(days: 1)
        ? const Duration(days: 1)
        : wait;
    _timer = Timer(capped.isNegative ? Duration.zero : capped, () {
      next.isDue(DateTime.now()) ? sendNow(next) : _arm();
    });
  }

  Future<void> sendNow(ScheduledMessage message) async {
    if (!_sending.add(message.id)) return;
    if (_messenger.byId(message.chatId) != null) {
      await _messenger.send(message.chatId, text: message.text);
    }
    await remove(message.id);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _changes.cancel();
    _chats.cancel();
    return super.close();
  }
}
