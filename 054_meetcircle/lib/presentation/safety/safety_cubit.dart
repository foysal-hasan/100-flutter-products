import 'package:meetcircle/core/core.dart';

import '../../domain/safety.dart';

/// Blocks, mutes and reports of the signed-in user.
class SafetyCubit extends CollectionCubit<SafetyRecord> {
  SafetyCubit(super.repository);

  bool isBlocked(String id) => items.isBlocked(id);

  bool isMuted(String id) => items.isMuted(id, DateTime.now());

  SafetyRecord? reportOn(String id) =>
      items.find(SafetyKind.report, id, DateTime.now());

  Future<void> block(String id, String name) async {
    if (!isBlocked(id)) await add(_record(SafetyKind.block, id, name));
  }

  Future<void> unblock(String id) => _clear(SafetyKind.block, id);

  Future<void> mute(String id, String name, MuteLength length) async {
    await _clear(SafetyKind.mute, id);
    final duration = length.duration;
    await add(
      _record(
        SafetyKind.mute,
        id,
        name,
        until: duration == null ? null : DateTime.now().add(duration),
      ),
    );
  }

  Future<void> unmute(String id) => _clear(SafetyKind.mute, id);

  Future<SafetyRecord> report(
    String id,
    String name,
    ReportReason reason,
    String note,
  ) async {
    final record = _record(
      SafetyKind.report,
      id,
      name,
      reason: reason,
      note: note.trim(),
    );
    await add(record);
    return record;
  }

  SafetyRecord _record(
    SafetyKind kind,
    String id,
    String name, {
    DateTime? until,
    ReportReason? reason,
    String note = '',
  }) => SafetyRecord(
    id: newId(),
    kind: kind,
    targetId: id,
    targetName: name,
    createdAt: DateTime.now(),
    until: until,
    reason: reason,
    note: note,
  );

  Future<void> _clear(SafetyKind kind, String targetId) async {
    final stale = items
        .where((r) => r.kind == kind && r.targetId == targetId)
        .toList();
    for (final record in stale) {
      await remove(record.id);
    }
  }
}
