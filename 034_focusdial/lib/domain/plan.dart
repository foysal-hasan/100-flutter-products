import 'package:focusdial/core/core.dart';

import 'focus.dart';

/// Focus rounds booked at a time of day.
class PlanBlock extends Entity {
  const PlanBlock({
    required this.id,
    required this.day,
    required this.start,
    required this.rounds,
    required this.length,
    required this.taskId,
    required this.presetId,
  });

  @override
  final String id;
  final DateTime day;

  /// Minutes after midnight.
  final int start;
  final int rounds;

  /// Total minutes including the breaks between rounds.
  final int length;
  final String taskId;
  final String presetId;

  int get end => start + length;

  PlanBlock copyWith({DateTime? day, int? start}) => PlanBlock(
    id: id,
    day: day ?? this.day,
    start: start ?? this.start,
    rounds: rounds,
    length: length,
    taskId: taskId,
    presetId: presetId,
  );

  @override
  List<Object?> get props => [id, day, start, rounds, length, taskId, presetId];
}

const minutesPerDay = 24 * 60;

String formatClock(int minutes) =>
    '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

List<PlanBlock> blocksOn(Iterable<PlanBlock> blocks, DateTime day) =>
    blocks.where((b) => b.day.isSameDay(day)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

/// The block of [others] that overlaps [block], if any. Touching ends are fine.
PlanBlock? findOverlap(PlanBlock block, Iterable<PlanBlock> others) => others
    .where(
      (o) =>
          o.id != block.id &&
          o.day.isSameDay(block.day) &&
          block.start < o.end &&
          o.start < block.end,
    )
    .firstOrNull;

/// Earliest start at or after [from] with [length] free minutes, on a
/// five-minute grid. Null when the day is full.
int? nextFreeStart(List<PlanBlock> day, int length, int from) {
  var start = (from / 5).ceil() * 5;
  for (final block in [...day]..sort((a, b) => a.start.compareTo(b.start))) {
    if (start + length <= block.start) break;
    if (block.end > start) start = (block.end / 5).ceil() * 5;
  }
  return start + length <= minutesPerDay ? start : null;
}

/// Finished rounds per block id. Sessions fill the blocks of their task in
/// order of time, so extra rounds never complete an unrelated block.
Map<String, int> roundsDone(
  List<PlanBlock> blocks,
  Iterable<FocusSession> sessions,
) {
  final left = <(DateTime, String), int>{};
  for (final s in sessions.where((s) => s.completed && s.taskId != null)) {
    left.update(
      (s.startedAt.dateOnly, s.taskId!),
      (n) => n + 1,
      ifAbsent: () => 1,
    );
  }
  final result = <String, int>{};
  for (final block in [...blocks]..sort((a, b) => a.start.compareTo(b.start))) {
    final key = (block.day.dateOnly, block.taskId);
    final available = left[key] ?? 0;
    final used = available < block.rounds ? available : block.rounds;
    result[block.id] = used;
    left[key] = available - used;
  }
  return result;
}

/// Moves the unfinished [leftovers] to [day], each into the next free slot from
/// [from] on. Blocks that no longer fit are left out.
List<PlanBlock> carryOver(
  List<PlanBlock> leftovers,
  List<PlanBlock> existing,
  DateTime day,
  int from,
) {
  final booked = [...existing];
  final moved = <PlanBlock>[];
  for (final block in leftovers) {
    final start = nextFreeStart(booked, block.length, from);
    if (start == null) continue;
    final next = block.copyWith(day: day.dateOnly, start: start);
    booked.add(next);
    moved.add(next);
  }
  return moved;
}
