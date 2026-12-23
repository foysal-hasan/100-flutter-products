import 'package:flutter_test/flutter_test.dart';
import 'package:posly/domain/access.dart';
import 'package:posly/domain/customer.dart';
import 'package:posly/domain/item.dart';
import 'package:posly/domain/notice.dart';
import 'package:posly/domain/report.dart';
import 'package:posly/domain/sale.dart';
import 'package:posly/domain/shift.dart';
import 'package:posly/domain/ticket.dart';

const _tea = TicketLine(itemId: 'i', name: 'Tea', priceCents: 500, quantity: 2);
const _bun = TicketLine(itemId: 'b', name: 'Bun', priceCents: 333, quantity: 1);
const _ticket = Ticket(discountPercent: 10, lines: [_tea]);

Sale _sale({
  Ticket ticket = _ticket,
  DateTime? date,
  List<Payment>? payments,
  List<Refund> refunds = const [],
  String shift = 'k',
}) => Sale(
  id: '${date ?? 1}',
  number: 1001,
  ticket: ticket,
  payments:
      payments ??
      [
        Payment(
          method: PaymentMethod.cash,
          cents: ticket.totalCents,
          tenderedCents: 2000,
        ),
      ],
  date: date ?? DateTime(2026, 1, 1, 9),
  staff: 'A',
  shiftId: shift,
  refunds: refunds,
);

Refund _refund(int cents, Map<String, int> units, {DateTime? at}) => Refund(
  units: units,
  cents: cents,
  method: PaymentMethod.cash,
  reason: 'r',
  staff: 'A',
  at: at ?? DateTime(2026, 1, 1, 10),
);

void main() {
  test('discount applies before tax and change needs full payment', () {
    expect(_ticket.discountCents, 100);
    expect(_ticket.taxCents, 72);
    expect(_ticket.totalCents, 972);
    expect(_ticket.changeFor(1000), 28);
    expect(_ticket.changeFor(900), isNull);
  });

  test('a reward never makes the ticket negative', () {
    const small = Ticket(
      hasReward: true,
      lines: [
        TicketLine(itemId: 'i', name: 'Tea', priceCents: 300, quantity: 1),
      ],
    );
    expect(small.rewardDiscountCents, 300);
    expect(small.totalCents, 0);
    expect(_ticket.copyWith(hasReward: true).netCents, 400);
  });

  test('identical lines merge, different options stay apart', () {
    const large = TicketLine(
      itemId: 'i',
      name: 'Tea',
      priceCents: 500,
      quantity: 1,
      options: [ItemOption('Large', 70)],
    );
    final ticket = _ticket.add(_tea).add(large);
    expect(ticket.lines, hasLength(2));
    expect(ticket.lines.first.quantity, 4);
    expect(ticket.lines.last.totalCents, 570);
    expect(ticket.unitsOf('i'), 5);
    expect(ticket.setQuantity(large.key, 0).lines, hasLength(1));
    final noted = ticket.setNote(_tea.key, 'hot');
    expect(noted.lines.first.note, 'hot');
    expect(noted.add(_tea).lines, hasLength(3));
    expect(
      noted.add(_tea).setNote(noted.lines.first.key, '').lines,
      hasLength(2),
    );
  });

  test('split payments: only cash gives change, only cards take tips', () {
    const plan = PaymentPlan(972);
    final first = plan.pay(PaymentMethod.card, 500, tip: 50)!;
    expect(first.dueCents, 472);
    expect(first.isComplete, isFalse);
    final done = first.pay(PaymentMethod.cash, 1000)!;
    expect(done.isComplete, isTrue);
    expect(done.changeCents, 528);
    expect(done.paidCents, 972);
    expect(plan.pay(PaymentMethod.card, 973), isNull);
    expect(plan.pay(PaymentMethod.cash, 1000, tip: 5), isNull);
    expect(plan.pay(PaymentMethod.cash, 0), isNull);
    expect(done.pay(PaymentMethod.cash, 1), isNull);
  });

  test('partial refunds add up to exactly the total', () {
    const ticket = Ticket(discountPercent: 15, lines: [_tea, _bun]);
    var sale = _sale(ticket: ticket);
    var returned = 0;
    for (final key in [_tea.key, _bun.key, _tea.key]) {
      final cents = sale.refundAmount({key: 1});
      returned += cents;
      sale = sale.withRefund(_refund(cents, {key: 1}));
    }
    expect(returned, ticket.totalCents);
    expect(sale.isRefunded, isTrue);
    expect(sale.refundableUnits(_tea), 0);
    expect(() => sale.refundAmount({_tea.key: 1}), throwsArgumentError);
  });

  test('the drawer expects float, cash, movements and minus refunds', () {
    final shift =
        Shift(
          id: 'k',
          openedAt: DateTime(2026, 1, 1, 8),
          openedBy: 'A',
          floatCents: 10000,
        ).addMovement(
          CashMovement(
            cents: -1500,
            reason: 'Milk',
            staff: 'A',
            at: DateTime(2026, 1, 1, 9),
          ),
        );
    final sales = [
      _sale(),
      _sale(payments: const [Payment(method: PaymentMethod.card, cents: 972)]),
      // An older sale refunded in cash during this shift.
      _sale(
        shift: 'old',
        refunds: [
          _refund(300, {_tea.key: 1}),
        ],
      ),
      _sale(
        shift: 'old',
        refunds: [
          _refund(300, {_tea.key: 1}, at: DateTime(2026, 1, 1, 7)),
        ],
      ),
    ];
    expect(DrawerSummary(shift, sales).expectedCents, 10000 + 972 - 1500 - 300);
    final closed = shift.close(
      countedCents: 9000,
      by: 'A',
      at: DateTime(2026, 1, 1, 18),
    );
    expect(DrawerSummary(closed, sales).varianceCents, -172);
  });

  test('points: earn per unit, spend a reward, return on refund', () {
    const customer = Customer(id: 'c', name: 'C', phone: '1', points: 120);
    expect(customer.afterSale(_ticket).points, 129);
    expect(
      customer.afterSale(_ticket.copyWith(hasReward: true)).points,
      120 - 100 + 4,
    );
    expect(customer.afterRefund(486, _ticket).points, 115);
    expect(
      const Customer(
        id: 'c',
        name: 'C',
        phone: '1',
        points: 2,
      ).afterRefund(972, _ticket).points,
      0,
    );
  });

  test('stock limits what can be added', () {
    const item = Item(
      id: 'i',
      name: 'Bun',
      category: 'Bakery',
      priceCents: 1,
      stock: 2,
    );
    expect(item.canAdd(1), isTrue);
    expect(item.canAdd(2), isFalse);
    expect(item.sold(5).stock, 0);
    expect(item.sold(-1).stock, 3);
    const untracked = Item(
      id: 'i',
      name: 'Tea',
      category: 'Tea',
      priceCents: 1,
    );
    expect(untracked.canAdd(500), isTrue);
    expect(untracked.sold(3), untracked);
  });

  test('reports count the chosen days and leave refunds out', () {
    final now = DateTime(2026, 1, 8, 12);
    final sales = [
      _sale(date: DateTime(2026, 1, 8, 9)),
      _sale(
        date: DateTime(2026, 1, 2, 10),
        refunds: [
          _refund(486, {_tea.key: 1}),
        ],
      ),
      _sale(date: DateTime(2026, 1, 1, 9)),
    ];
    final today = SalesReport.of(ReportRange.today, sales, now);
    expect(today.netCents, 972);
    expect(today.byHour, [(9, 972)]);
    final week = SalesReport.of(ReportRange.week, sales, now);
    expect(week.sales, hasLength(2));
    expect(week.netCents, 972 + 486);
    expect(week.topItems, [('Tea', 3, 1500)]);
    expect(SalesReport.before(ReportRange.week, sales, now).netCents, 972);
    expect(SalesReport.of(ReportRange.today, const [], now).averageCents, 0);
  });

  test('large drawer differences and old tickets raise alerts', () {
    Shift shift(int counted) => Shift(
      id: 'k$counted',
      openedAt: DateTime(2026, 1, 7, 8),
      openedBy: 'A',
      floatCents: 1000,
      closedAt: DateTime(2026, 1, 7, 18),
      closedBy: 'A',
      countedCents: counted,
    );
    final result = notices(
      items: const [],
      shifts: [shift(800), shift(799)],
      sales: const [],
      openTickets: [
        OpenTicket(
          id: 't',
          ticket: _ticket.copyWith(name: 'Table 1'),
          openedAt: DateTime(2026, 1, 8, 9),
          staff: 'A',
        ),
      ],
      money: (c) => '$c',
      now: DateTime(2026, 1, 8, 12),
    );
    expect(result.map((n) => n.kind), [
      NoticeKind.oldTicket,
      NoticeKind.variance,
    ]);
    expect(Role.cashier.maxDiscount, 10);
  });
}
