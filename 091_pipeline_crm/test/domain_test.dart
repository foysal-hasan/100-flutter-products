import 'package:flutter_test/flutter_test.dart';
import 'package:pipeline_crm/domain/activity.dart';
import 'package:pipeline_crm/domain/contact.dart';
import 'package:pipeline_crm/domain/deal.dart';
import 'package:pipeline_crm/domain/deal_health.dart';
import 'package:pipeline_crm/domain/forecast.dart';
import 'package:pipeline_crm/domain/notice.dart';
import 'package:pipeline_crm/domain/quote.dart';
import 'package:pipeline_crm/domain/team.dart';

final _now = DateTime(2026, 12, 20, 12);

Deal deal(
  double value,
  DealStage stage,
  DateTime close, {
  String id = 'd',
  String owner = currentMemberId,
  DateTime? touched,
  DateTime? closedAt,
  LossReason? reason,
}) => Deal(
  id: id,
  title: 'Deal, "big"',
  contactId: 'c',
  companyId: 'o',
  ownerId: owner,
  value: value,
  stage: stage,
  closeDate: close,
  createdAt: DateTime(2026, 11),
  lastTouch: touched ?? _now,
  closedAt: closedAt,
  lossReason: reason,
);

Quote quote({
  double discount = 0,
  double tax = 0,
  QuoteStatus status = QuoteStatus.draft,
  DateTime? valid,
  bool empty = false,
}) => Quote(
  id: 'q',
  number: 'Q-1004',
  dealId: 'd',
  lines: empty
      ? const []
      : const [
          QuoteLine(
            itemId: 'a',
            name: 'A',
            unit: 'x',
            priceCents: 333,
            quantity: 3,
          ),
        ],
  createdAt: _now,
  validUntil: valid ?? DateTime(2027),
  discount: discount,
  tax: tax,
  status: status,
);

void main() {
  test('forecast splits won and weighted value and crosses year end', () {
    final months = monthlyForecast(
      [
        deal(1000, DealStage.lead, DateTime(2027, 1, 5)),
        deal(500, DealStage.won, DateTime(2027, 1, 5), closedAt: _now),
        deal(900, DealStage.lost, DateTime(2026, 12, 5)),
      ],
      _now,
      count: 2,
    );
    expect(months.map((m) => m.won), [500, 0]);
    expect(months.map((m) => m.weighted), [0, 100]);
  });

  test('win rate ignores open deals and handles none closed', () {
    expect(winRate([deal(1, DealStage.lead, _now)]), 0);
    expect(
      winRate([deal(1, DealStage.won, _now), deal(2, DealStage.lost, _now)]),
      0.5,
    );
  });

  test('losing needs a reason and reopening clears the outcome', () {
    final open = deal(10, DealStage.proposal, _now);
    expect(() => open.moveTo(DealStage.lost, _now), throwsArgumentError);
    final lost = open.moveTo(DealStage.lost, _now, reason: LossReason.price);
    expect(lost.closedAt, _now);
    final reopened = lost.moveTo(DealStage.negotiation, _now);
    expect(reopened.closedAt, isNull);
    expect(reopened.lossReason, isNull);
  });

  test('a deal turns idle one day after the stage limit', () {
    Deal touched(int days) => deal(
      1,
      DealStage.negotiation,
      _now,
      touched: _now.subtract(Duration(days: days)),
    );
    expect(touched(7).isIdle(_now), isFalse);
    expect(touched(8).isIdle(_now), isTrue);
    expect(
      deal(1, DealStage.won, _now, touched: DateTime(2020)).isIdle(_now),
      isFalse,
    );
  });

  test('health flags a passed close date and a missing next step', () {
    final late = deal(1, DealStage.lead, DateTime(2026, 12, 19));
    expect(healthIssues(late, const [], _now), [
      HealthIssue.pastClose,
      HealthIssue.noNextStep,
    ]);
    final dueToday = deal(1, DealStage.lead, DateTime(2026, 12, 20));
    final step = Activity(
      id: 'a',
      dealId: 'd',
      ownerId: 'me',
      type: ActivityType.call,
      subject: 's',
      due: _now,
    );
    expect(healthIssues(dueToday, [step], _now), isEmpty);
  });

  test('quote totals round to cents and tax follows the discount', () {
    final q = quote(discount: 10, tax: 7.5);
    expect(q.subtotalCents, 999);
    expect(q.discountCents, 100);
    expect(q.netCents, 899);
    expect(q.taxCents, 67);
    expect(q.totalCents, 966);
  });

  test('discounts above 15 percent need a manager', () {
    expect(
      quote(discount: 15).nextStatus(_now, canApprove: false),
      QuoteStatus.approved,
    );
    expect(
      quote(discount: 18).nextStatus(_now, canApprove: false),
      QuoteStatus.pending,
    );
    expect(
      quote(discount: 18).nextStatus(_now, canApprove: true),
      QuoteStatus.approved,
    );
    expect(
      quote(status: QuoteStatus.pending).nextStatus(_now, canApprove: false),
      isNull,
    );
  });

  test('expired and empty quotes cannot advance', () {
    final expired = quote(
      status: QuoteStatus.sent,
      valid: DateTime(2026, 12, 19),
    );
    expect(expired.nextStatus(_now, canApprove: true), isNull);
    expect(quote(empty: true).nextStatus(_now, canApprove: true), isNull);
    expect(quote(valid: DateTime(2026, 12, 20)).isExpired(_now), isFalse);
    expect(nextQuoteNumber([quote()]), 'Q-1005');
    expect(nextQuoteNumber(const []), 'Q-1001');
  });

  test('reps edit own deals, managers all, viewers none', () {
    final own = deal(1, DealStage.lead, _now);
    final other = deal(1, DealStage.lead, _now, owner: 'm2');
    expect(const Access(Role.rep).canEdit(own), isTrue);
    expect(const Access(Role.rep).canEdit(other), isFalse);
    expect(const Access(Role.manager).canEdit(other), isTrue);
    expect(const Access(Role.viewer).canEdit(own), isFalse);
  });

  test('leaderboard counts only wins of the current quarter', () {
    final results = leaderboard(
      const [
        Member(id: 'me', name: 'A', target: 1000),
        Member(id: 'm2', name: 'B', target: 0),
      ],
      [
        deal(500, DealStage.won, _now, closedAt: DateTime(2026, 10)),
        deal(900, DealStage.won, _now, closedAt: DateTime(2026, 9, 30)),
      ],
      _now,
    );
    expect(results.first.won, 500);
    expect(results.first.attainment, 0.5);
    expect(results.last.attainment, 0);
  });

  test('approvals reach managers only', () {
    List<Notice> inbox(Role role) => notices(
      deals: [deal(1, DealStage.proposal, DateTime(2027))],
      activities: const [],
      quotes: [quote(discount: 18, status: QuoteStatus.pending)],
      access: Access(role),
      now: _now,
    );
    expect(inbox(Role.rep), isEmpty);
    expect(inbox(Role.manager).single.kind, NoticeKind.approval);
  });

  test('duplicate contacts match on email or phone digits', () {
    const ana = Contact(
      id: '1',
      name: 'Ana',
      companyId: 'o',
      role: 'r',
      email: 'ana@example.com',
      phone: '+1 555 0101',
    );
    expect(findDuplicate([ana], email: ' ANA@example.com', phone: ''), ana);
    expect(findDuplicate([ana], email: 'x@y.zz', phone: '15550101'), ana);
    expect(
      findDuplicate([ana], email: ana.email, phone: '', exceptId: '1'),
      isNull,
    );
  });

  test('csv quotes commas and neutralises formulas', () {
    final csv = dealsCsv(
      [deal(5, DealStage.lead, DateTime(2027, 1, 2))],
      company: (_) => '=SUM(A1)',
      owner: (_) => 'Me',
    );
    expect(
      csv.split('\n').last,
      '"Deal, ""big""",\'=SUM(A1),Me,Lead,5.00,2027-01-02',
    );
  });
}
