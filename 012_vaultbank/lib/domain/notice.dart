import 'package:vaultbank/core/core.dart';

import 'bank.dart';

enum NoticeKind {
  paymentFailed,
  paymentSoon,
  moneyIn,
  largePayment,
  lowBalance,
  cardExpiring,
  limitNear,
  disputeOpen,
  vaultReached,
}

/// One entry of the inbox. Ids are stable per event.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.date,
    required this.subject,
    required this.targetId,
    this.amount = 0,
  });

  final String id;
  final NoticeKind kind;
  final DateTime date;
  final String subject;

  /// Transaction, card, account, vault or scheduled payment id.
  final String targetId;
  final double amount;

  @override
  List<Object?> get props => [id, kind, date, subject, targetId, amount];
}

/// Derives the inbox from the customer's data, newest first.
List<Notice> buildNotices(
  Bank bank, {
  required DateTime now,
  double largePayment = 300,
  double lowBalance = 100,
}) {
  final today = now.dateOnly;
  final month = '${now.year}-${now.month}';
  final recent = now.subtract(const Duration(days: 21));
  return <Notice>[
    for (final s in bank.scheduled) ...[
      if (s.failedOn != null)
        Notice(
          id: 'failed-${s.id}-${s.failedOn!.toIso8601String()}',
          kind: NoticeKind.paymentFailed,
          date: s.failedOn!,
          subject: bank.payee(s.payeeId)?.name ?? 'Deleted payee',
          targetId: s.id,
          amount: s.amount,
        )
      else if (!s.isPaused && s.nextDate.difference(today).inDays <= 2)
        Notice(
          id: 'soon-${s.id}-${s.nextDate.toIso8601String()}',
          kind: NoticeKind.paymentSoon,
          date: today,
          subject: bank.payee(s.payeeId)?.name ?? 'Deleted payee',
          targetId: s.id,
          amount: s.amount,
        ),
    ],
    for (final t in bank.transactions)
      if (t.date.isAfter(recent) && t.category != 'Transfer')
        if (!t.isOutgoing || t.amount <= -largePayment)
          Notice(
            id: 'tx-${t.id}',
            kind: t.isOutgoing ? NoticeKind.largePayment : NoticeKind.moneyIn,
            date: t.date,
            subject: t.title,
            targetId: t.id,
            amount: t.amount.abs(),
          ),
    for (final a in bank.accounts)
      if (a.balance < lowBalance)
        Notice(
          id: 'low-${a.id}-$month',
          kind: NoticeKind.lowBalance,
          date: today,
          subject: a.name,
          targetId: a.id,
          amount: a.balance,
        ),
    for (final c in bank.cards)
      if (!c.isCancelled) ...[
        if (c.expiresSoon(now))
          Notice(
            id: 'expiry-${c.id}',
            kind: NoticeKind.cardExpiring,
            date: today,
            subject: c.label,
            targetId: c.id,
          ),
        if (c.monthlyLimit > 0 &&
            c.spentIn(bank.transactions, now) >= c.monthlyLimit * 0.8)
          Notice(
            id: 'limit-${c.id}-$month',
            kind: NoticeKind.limitNear,
            date: today,
            subject: c.label,
            targetId: c.id,
            amount: c.monthlyLimit - c.spentIn(bank.transactions, now),
          ),
      ],
    for (final d in bank.disputes)
      if (!d.isClosed)
        Notice(
          id: 'dispute-${d.id}',
          kind: NoticeKind.disputeOpen,
          date: d.openedAt,
          subject: bank.transaction(d.transactionId)?.title ?? 'A purchase',
          targetId: d.transactionId,
        ),
    for (final v in bank.vaults)
      if (v.isReached)
        Notice(
          id: 'vault-${v.id}-${v.target}',
          kind: NoticeKind.vaultReached,
          date: today,
          subject: v.name,
          targetId: v.id,
          amount: v.saved,
        ),
  ]..sort((a, b) => b.date.compareTo(a.date));
}
