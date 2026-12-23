import 'package:chatterbox/core/core.dart';

enum SafetyKind { block, mute, report }

enum ReportReason {
  spam('Spam or scam', 'Unwanted promotion, phishing or fake offers'),
  harassment('Harassment or bullying', 'Insults, threats or repeated contact'),
  hate('Hate speech', 'Attacks on who someone is'),
  impersonation('Pretending to be someone', 'A fake or stolen identity'),
  harm('Risk of harm', 'Violence, self-harm or dangerous acts'),
  other('Something else', 'Tell us in your own words');

  const ReportReason(this.label, this.detail);

  final String label;
  final String detail;
}

enum MuteLength {
  hour('1 hour', Duration(hours: 1)),
  workday('8 hours', Duration(hours: 8)),
  week('1 week', Duration(days: 7)),
  always('Until I turn it back on', null);

  const MuteLength(this.label, this.duration);

  final String label;
  final Duration? duration;
}

/// A block, mute or report made by the signed-in user.
class SafetyRecord extends Entity {
  const SafetyRecord({
    required this.id,
    required this.kind,
    required this.targetId,
    required this.targetName,
    required this.createdAt,
    this.until,
    this.reason,
    this.note = '',
  });

  @override
  final String id;
  final SafetyKind kind;
  final String targetId;
  final String targetName;
  final DateTime createdAt;

  /// End of a temporary mute; null lasts until removed.
  final DateTime? until;
  final ReportReason? reason;
  final String note;

  bool isActive(DateTime now) => until == null || now.isBefore(until!);

  /// Short code quoted when following up on a report.
  String get reference =>
      'R-${(id.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) % 900000) + 100000)}';

  @override
  List<Object?> get props => [
    id,
    kind,
    targetId,
    targetName,
    createdAt,
    until,
    reason,
    note,
  ];
}

extension SafetyRules on List<SafetyRecord> {
  SafetyRecord? find(SafetyKind kind, String targetId, DateTime now) {
    for (final record in this) {
      if (record.kind == kind &&
          record.targetId == targetId &&
          record.isActive(now)) {
        return record;
      }
    }
    return null;
  }

  bool isBlocked(String id) =>
      any((record) => record.kind == SafetyKind.block && record.targetId == id);

  bool isMuted(String id, DateTime now) =>
      find(SafetyKind.mute, id, now) != null;
}

/// Explains why a report cannot be sent yet, or null when it can.
String? validateReport(ReportReason? reason, String note) {
  if (reason == null) return 'Choose what is wrong';
  if (reason == ReportReason.other && note.trim().length < 10) {
    return 'Describe the problem in at least 10 characters';
  }
  return null;
}
