import 'package:flutter_test/flutter_test.dart';
import 'package:timesheet_pro/data/repositories.dart';
import 'package:timesheet_pro/domain/alerts.dart';
import 'package:timesheet_pro/domain/expense.dart';
import 'package:timesheet_pro/domain/invoice.dart';
import 'package:timesheet_pro/domain/project.dart';
import 'package:timesheet_pro/domain/report.dart';
import 'package:timesheet_pro/domain/time_entry.dart';
import 'package:timesheet_pro/domain/week.dart';

const _client = Client(id: 'c', name: 'Client');
const _project = Project(
  id: 'p',
  name: 'Site',
  clientId: 'c',
  rateCents: 10000,
  color: 0,
  budgetHours: 10,
);

TimeEntry _entry(
  DateTime start,
  int minutes, {
  String project = 'p',
  String task = '',
  bool billable = true,
  String invoiceId = '',
}) => TimeEntry(
  id: '$start$project',
  projectId: project,
  start: start,
  duration: Duration(minutes: minutes),
  task: task,
  billable: billable,
  invoiceId: invoiceId,
);

Invoice _invoice({
  InvoiceStage stage = InvoiceStage.sent,
  List<InvoiceLine> lines = const [InvoiceLine(label: 'a', cents: 3333)],
}) => Invoice(
  id: 'i',
  number: 7,
  clientId: 'c',
  issued: DateTime(2026, 5),
  due: DateTime(2026, 5, 15),
  lines: lines,
  taxPercent: 20,
  stage: stage,
);

void main() {
  final monday = DateTime(2026, 5, 4);

  group('money', () {
    test('earnings multiply hours by the project rate', () {
      expect(earningsCents([_entry(monday, 90)], [_project]), 15000);
      expect(earningsCents([_entry(monday, 90)], []), 0);
      expect(
        earningsCents([_entry(monday, 90, billable: false)], [_project]),
        0,
      );
    });

    test('each entry is rounded up on its own', () {
      final entries = [
        _entry(monday, 16),
        _entry(monday.add(const Duration(hours: 1)), 15),
      ];
      expect(
        earningsCents(entries, [_project], rounding: Rounding.fifteen),
        7500,
      );
    });

    test('tax is rounded to the cent', () {
      expect(_invoice().taxCents, 667);
      expect(_invoice().totalCents, 4000);
    });
  });

  group('weeks', () {
    test('run Monday to Sunday by default', () {
      expect(weekStart(DateTime(2026, 5, 10, 20)), monday);
      expect(
        weekStart(DateTime(2026, 5, 10, 20), firstDay: DateTime.sunday),
        DateTime(2026, 5, 10),
      );
      final entries = [
        _entry(DateTime(2026, 5, 10, 23), 60),
        _entry(DateTime(2026, 5, 11), 60),
      ];
      expect(entriesInWeek(entries, monday), hasLength(1));
      expect(hoursByDay(entries, monday).last, 1);
    });

    test('submission locks its seven days only', () {
      final submissions = [
        WeekSubmission(id: weekId(monday), submittedAt: monday),
      ];
      expect(lockReason(_entry(monday, 5), submissions), isNotNull);
      expect(lockReason(_entry(DateTime(2026, 5, 11), 5), submissions), isNull);
      expect(lockReason(_entry(monday, 5, invoiceId: 'i'), []), isNotNull);
    });

    test('grid lists busy projects first, then pinned ones', () {
      final rows = weekGrid(
        [_entry(monday, 30, project: 'a'), _entry(monday, 60, project: 'b')],
        monday,
        pinned: ['c', 'a'],
      );
      expect(rows.map((r) => r.projectId), ['b', 'a', 'c']);
      expect(rows.first.days.first.inMinutes, 60);
    });
  });

  group('timer', () {
    String id() => 'x';
    test('splits work at midnight', () {
      final timer = RunningTimer(
        projectId: 'p',
        startedAt: DateTime(2026, 5, 4, 23, 30),
      );
      final entries = timer.finish(DateTime(2026, 5, 5, 0, 45), id);
      expect(entries.map((e) => e.duration.inMinutes), [30, 45]);
      expect(entries.last.start, DateTime(2026, 5, 5));
    });

    test('logs nothing for a start in the future', () {
      final timer = RunningTimer(projectId: 'p', startedAt: monday);
      expect(timer.finish(DateTime(2026, 5, 3), id), isEmpty);
    });
  });

  test('new entries start after the last one of the day', () {
    expect(nextFreeStart(monday, []), DateTime(2026, 5, 4, 9));
    expect(
      nextFreeStart(monday, [_entry(DateTime(2026, 5, 4, 10), 45)]),
      DateTime(2026, 5, 4, 10, 45),
    );
  });

  group('invoices', () {
    test('charge unbilled, billable work up to the date', () {
      final work = BillableWork(
        client: _client,
        projects: [_project],
        entries: [
          _entry(monday, 60, task: 'Design'),
          _entry(monday.add(const Duration(hours: 2)), 30, task: 'Design'),
          _entry(monday.add(const Duration(hours: 4)), 60, invoiceId: 'old'),
          _entry(DateTime(2026, 5, 6), 60),
          _entry(monday.add(const Duration(hours: 6)), 60, billable: false),
        ],
        expenses: [
          Expense(
            id: 'e',
            projectId: 'p',
            date: monday,
            description: 'Train',
            cents: 1250,
          ),
        ],
        until: DateTime(2026, 5, 5),
      );
      final lines = work.lines(Rounding.none);
      expect(lines.map((l) => (l.label, l.cents)), [
        ('Site: Design', 15000),
        ('Train', 1250),
      ]);
    });

    test('become overdue the day after the due date', () {
      final sent = _invoice();
      expect(sent.status(DateTime(2026, 5, 15, 23)), InvoiceStatus.sent);
      expect(sent.status(DateTime(2026, 5, 16)), InvoiceStatus.overdue);
      expect(
        _invoice(stage: InvoiceStage.paid).status(DateTime(2027)),
        InvoiceStatus.paid,
      );
      expect(nextInvoiceNumber([sent]), 8);
      expect(nextInvoiceNumber([]), 1);
    });
  });

  test('alerts cover overlaps, budgets, invoices and open weeks', () {
    final entries = [
      _entry(DateTime(2026, 5, 5, 9), 500),
      _entry(DateTime(2026, 5, 5, 10), 60, project: 'q'),
    ];
    List<AlertKind> kinds(List<WeekSubmission> submissions) => buildAlerts(
      now: DateTime(2026, 5, 20),
      entries: entries,
      projects: [_project],
      invoices: [_invoice()],
      submissions: submissions,
    ).map((a) => a.kind).toList();
    expect(kinds([]), [AlertKind.overdue, AlertKind.budget, AlertKind.overlap]);
    expect(
      kinds([WeekSubmission(id: weekId(monday), submittedAt: monday)]),
      isNot(contains(AlertKind.overlap)),
    );
  });

  test('report periods step across years', () {
    final (from, to) = ReportPeriod.quarter.range(DateTime(2026, 2, 3), -1);
    expect((from, to), (DateTime(2025, 10), DateTime(2026)));
  });

  test('CSV quotes text and lists entries in order', () {
    final csv = toCsv([_entry(monday, 90, task: 'Say "hi"')], [_project], [
      _client,
    ]);
    expect(
      csv.split('\n').last,
      '2026-05-04,00:00,01:30,1.50,"Client","Site","Say ""hi""","",yes,150.00',
    );
  });

  test('billable share ignores internal time', () {
    final entries = [
      _entry(monday, 60),
      _entry(monday, 60, project: 'internal'),
    ];
    expect(billableShare(entries, [_project]), 0.5);
    expect(billableShare([], [_project]), 0);
  });

  test('invoices survive the JSON mapping', () {
    expect(invoiceFromJson(invoiceToJson(_invoice())), _invoice());
  });
}
