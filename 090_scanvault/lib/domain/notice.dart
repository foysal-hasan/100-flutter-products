import 'document.dart';
import 'insights.dart';

enum NoticeKind { expired, expiring, bin }

/// An inbox entry computed from expiry dates and the bin.
class Notice {
  const Notice({
    required this.id,
    required this.kind,
    required this.document,
    required this.days,
  });

  final String id;
  final NoticeKind kind;
  final ScanDocument document;

  /// Days until the date, negative when it has passed.
  final int days;
}

/// Bin entries are announced during their last [binWarning] days.
List<Notice> buildNotices({
  required List<ScanDocument> documents,
  required DateTime now,
  required int warnDays,
  required int retentionDays,
  int binWarning = 5,
}) => [
  for (final d in expiring(documents, now, warnDays: warnDays))
    Notice(
      id:
          'expiry-${d.id}-${d.expiresOn!.toIso8601String()}-'
          '${d.daysLeft(now)! < 0}',
      kind: d.daysLeft(now)! < 0 ? NoticeKind.expired : NoticeKind.expiring,
      document: d,
      days: d.daysLeft(now)!,
    ),
  for (final d in documents)
    if (d.isDeleted && d.daysInBin(now, retentionDays) <= binWarning)
      Notice(
        id: 'bin-${d.id}-${d.deletedAt!.toIso8601String()}',
        kind: NoticeKind.bin,
        document: d,
        days: d.daysInBin(now, retentionDays),
      ),
];
