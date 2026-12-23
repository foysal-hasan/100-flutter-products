import 'package:invoicely/app.dart';
import 'package:invoicely/data/mock_seed.dart';
import 'package:invoicely/domain/client.dart';
import 'package:invoicely/domain/document.dart';
import 'package:invoicely/domain/estimate.dart';
import 'package:invoicely/domain/invoice.dart';
import 'package:invoicely/domain/recurring.dart';
import 'package:invoicely/domain/reports.dart';
import 'package:invoicely/domain/work.dart';
import 'support/test_app.dart';

const _totals = Totals(
  items: [
    LineItem(description: 'a', quantity: 2, rate: 50),
    LineItem(description: 'b', quantity: 1.5, rate: 20),
  ],
  taxPercent: 10,
);

Invoice _invoice({String id = '1', int number = 7, bool sent = true}) =>
    Invoice(
      id: id,
      number: number,
      clientId: 'c',
      totals: _totals,
      issued: DateTime(2026),
      due: DateTime(2026, 1, 15),
      sentOn: sent ? DateTime(2026) : null,
    );

Payment _payment(double amount, DateTime date, {String invoice = '1'}) =>
    Payment(
      id: '$invoice$amount$date',
      invoiceId: invoice,
      amount: amount,
      date: date,
      method: PaymentMethod.transfer,
    );

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'invoicely',
    seed: mockSeed,
    app: (s) => InvoicelyApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'invoicely',
    seed: mockSeed,
    app: (s) => InvoicelyApp(services: s),
  );

  group('totals', () {
    test('include tax and round to cents', () {
      expect(_totals.subtotal, 130);
      expect(_totals.tax, 13);
      expect(_totals.total, 143);
      const third = Totals(
        items: [LineItem(description: 'x', quantity: 0.33, rate: 99.99)],
        taxPercent: 7.5,
      );
      expect(third.subtotal, 33);
      expect(third.tax, 2.48);
    });

    test('discount lowers the taxable amount, untaxed lines stay untaxed', () {
      const totals = Totals(
        items: [
          LineItem(description: 'work', quantity: 1, rate: 100),
          LineItem(description: 'fare', quantity: 1, rate: 50, taxable: false),
        ],
        discountPercent: 10,
        taxPercent: 20,
      );
      expect(totals.discount, 15);
      expect(totals.tax, 18);
      expect(totals.total, 153);
    });
  });

  group('invoice status', () {
    InvoiceView view(DateTime now, [List<Payment> payments = const []]) =>
        InvoiceView(_invoice(), payments, now);

    test('follows the due date and payments', () {
      expect(view(DateTime(2026, 1, 15)).status, InvoiceStatus.sent);
      expect(view(DateTime(2026, 1, 16)).status, InvoiceStatus.overdue);
      final half = [_payment(43, DateTime(2026, 1, 5))];
      expect(view(DateTime(2026, 1, 10), half).status, InvoiceStatus.partial);
      final all = [...half, _payment(100, DateTime(2026, 1, 20))];
      final paid = view(DateTime(2026, 2), all);
      expect(paid.status, InvoiceStatus.paid);
      expect(paid.daysToPay, 19);
    });

    test('payments cannot exceed the balance', () {
      final open = view(DateTime(2026, 1, 10), [
        _payment(43, DateTime(2026, 1, 5)),
      ]);
      expect(open.validatePayment(100), isNull);
      expect(open.validatePayment(100.01), isNotNull);
      expect(open.validatePayment(0), isNotNull);
      expect(open.canVoid, isFalse);
      final draft = InvoiceView(
        _invoice(sent: false),
        const [],
        DateTime(2026),
      );
      expect(draft.validatePayment(1), isNotNull);
      expect(draft.canDelete, isTrue);
    });

    test('sending late keeps the agreed payment terms', () {
      final sent = _invoice(sent: false).send(DateTime(2026, 1, 10, 9));
      expect(sent.issued, DateTime(2026, 1, 10));
      expect(sent.due, DateTime(2026, 1, 24));
    });

    test('only one reminder per day', () {
      final now = DateTime(2026, 1, 20, 9);
      final reminded = InvoiceView(_invoice().remind(now), const [], now);
      expect(reminded.canRemind, isFalse);
      expect(
        InvoiceView(
          reminded.invoice,
          const [],
          DateTime(2026, 1, 21, 8),
        ).canRemind,
        isTrue,
      );
    });
  });

  test('estimates expire, convert and count towards the win rate', () {
    final estimate = Estimate(
      id: 'e',
      number: 3,
      clientId: 'c',
      title: 'Site',
      totals: _totals,
      issued: DateTime(2026),
      validUntil: DateTime(2026, 1, 10),
      answer: EstimateStatus.sent,
    );
    expect(estimate.statusOn(DateTime(2026, 1, 10)), EstimateStatus.sent);
    expect(estimate.statusOn(DateTime(2026, 1, 11)), EstimateStatus.expired);
    final invoice = estimate.toInvoice(
      id: 'i',
      number: 9,
      termDays: 30,
      on: DateTime(2026, 1, 31),
    );
    expect(invoice.due, DateTime(2026, 3, 2));
    expect(invoice.totals.total, 143);
    expect(winRate([estimate]), isNull);
    expect(
      winRate([
        estimate.copyWith(answer: EstimateStatus.accepted),
        estimate.copyWith(answer: EstimateStatus.declined),
      ]),
      0.5,
    );
  });

  test('schedules catch up on missed months and keep their day', () {
    final schedule = RecurringInvoice(
      id: 'r',
      title: 'Care',
      clientId: 'c',
      totals: _totals,
      cadence: Cadence.monthly,
      nextOn: DateTime(2026, 1, 31),
      anchorDay: 31,
    );
    var ids = 0;
    final result = schedule.generate(
      DateTime(2026, 3, 1),
      firstNumber: 20,
      newId: () => '${ids++}',
    );
    expect(result.invoices.map((i) => i.issued), [
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
    ]);
    expect(result.invoices.map((i) => i.number), [20, 21]);
    expect(result.schedule.nextOn, DateTime(2026, 3, 31));
    expect(schedule.copyWith(paused: true).isReady(DateTime(2027)), isFalse);
  });

  test('unbilled work merges by task and passes costs on untaxed', () {
    TimeEntry time(String id, int minutes, {String? invoiceId}) => TimeEntry(
      id: id,
      clientId: 'c',
      task: 'Design',
      minutes: minutes,
      rate: 90,
      date: DateTime(2026),
      invoiceId: invoiceId,
    );
    final lines = billWork(
      [time('1', 50), time('2', 40), time('3', 60, invoiceId: 'i')],
      [
        Expense(
          id: 'x',
          vendor: 'Rail',
          category: ExpenseCategory.travel,
          amount: 38.4,
          date: DateTime(2026),
          clientId: 'c',
        ),
      ],
    );
    expect(lines.length, 2);
    expect(lines.first.quantity, 1.5);
    expect(lines.first.total, 135);
    expect(lines.last.taxable, isFalse);
  });

  test('durations are read in three formats', () {
    expect(parseDuration('1:30'), 90);
    expect(parseDuration('1.5'), 90);
    expect(parseDuration('90m'), 90);
    expect(parseDuration('2h'), 120);
    expect(parseDuration('1:75'), isNull);
    expect(parseDuration('25'), isNull);
    expect(parseDuration('abc'), isNull);
  });

  group('reports', () {
    test('tax is recognised in proportion to what was paid', () {
      final view = InvoiceView(_invoice(), [
        _payment(71.5, DateTime(2026, 3, 31)),
        _payment(71.5, DateTime(2026, 4, 1)),
      ], DateTime(2026, 5));
      expect(quarterStart(DateTime(2026, 5, 9)), DateTime(2026, 4));
      expect(taxCollected([view], DateTime(2026), DateTime(2026, 4)), 6.5);
    });

    test('receivables are grouped by lateness', () {
      final view = InvoiceView(_invoice(), const [], DateTime(2026, 2, 14));
      expect(receivables([view])[AgeBand.days30], 143);
      final later = InvoiceView(_invoice(), const [], DateTime(2026, 2, 15));
      expect(receivables([later])[AgeBand.days60], 143);
    });

    test('client summary averages days to pay', () {
      const client = Client(id: 'c', name: 'A', company: 'B', email: 'a@b.cc');
      final now = DateTime(2026, 3);
      final summary = ClientSummary(client, [
        InvoiceView(_invoice(), [_payment(143, DateTime(2026, 1, 11))], now),
        InvoiceView(_invoice(id: '2', number: 8), [
          _payment(143, DateTime(2026, 1, 21), invoice: '2'),
        ], now),
      ]);
      expect(summary.averageDaysToPay, 15);
      expect(summary.outstanding, 0);
      expect(summary.paid, 286);
    });
  });

  test('search matches number and client, sort by amount', () {
    final now = DateTime(2026);
    final views = [
      InvoiceView(_invoice(), const [], now),
      InvoiceView(_invoice(id: '2', number: 12), const [], now),
    ];
    String name(String id) => 'Harbour';
    expect(findInvoices(views, clientName: name, query: '12').length, 1);
    expect(findInvoices(views, clientName: name, query: 'harb').length, 2);
    expect(
      findInvoices(views, clientName: name, status: InvoiceStatus.paid),
      isEmpty,
    );
  });

  testWidgets('sends a draft, then settles it in two payments', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Kitebridge Labs').first);
    await tester.tap(find.text('Mark as sent'));
    await settle(tester);
    await tester.tap(find.text('Add payment'));
    await settle(tester);
    await tester.tap(find.text('Half'));
    await tester.ensureVisible(find.text('Save payment'));
    await tester.tap(find.text('Save payment'));
    await settle(tester);
    expect(find.text('50% paid'), findsOneWidget);
    await tester.tap(find.text('Add payment'));
    await settle(tester);
    await tester.ensureVisible(find.text('Save payment'));
    await tester.tap(find.text('Save payment'));
    await settle(tester);
    expect(find.text('PAID'), findsOneWidget);
    expect(find.text('Add payment'), findsNothing);
    await _finish(tester);
  });

  testWidgets('bills unbilled work onto a new invoice', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Northlight Studio'));
    await tester.tap(find.widgetWithText(FilledButton, 'New invoice'));
    await settle(tester);
    await tester.tap(find.textContaining('of unbilled work'));
    await settle(tester);
    expect(find.textContaining('of unbilled work'), findsNothing);
    await tester.tap(find.text('Save draft'));
    await settle(tester);
    expect(find.text('Email templates'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.textContaining('is not billed yet'), findsNothing);
    await _finish(tester);
  });

  testWidgets('turns an accepted estimate into an invoice', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.tap(find.text('Estimates'));
    await settle(tester);
    await tester.open(find.text('Workshop slide templates'));
    await tester.tap(find.text('Create invoice'));
    await settle(tester);
    expect(find.text('INV-1063'), findsWidgets);
    expect(find.text('Mark as sent'), findsOneWidget);
    await _finish(tester);
  });
}
