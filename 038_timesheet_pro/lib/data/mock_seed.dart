import 'package:timesheet_pro/core/core.dart';

import '../domain/expense.dart';
import '../domain/invoice.dart';
import '../domain/time_entry.dart';
import '../domain/week.dart';
import 'repositories.dart';

final DateTime _today = DateTime.now().dateOnly;
final DateTime _monday = weekStart(_today);

const List<Json> _clients = [
  {
    'id': 'harbour',
    'name': 'Harbour Lane',
    'contact': 'Ines Duarte',
    'email': 'ines@harbourlane.example',
    'address': '4 Quayside, Saltmere',
    'termsDays': 14,
  },
  {
    'id': 'bean',
    'name': 'Bean Theory',
    'contact': 'Omar Lind',
    'email': 'omar@beantheory.example',
    'address': '21 Mill Row, Oakfield',
    'termsDays': 14,
  },
  {
    'id': 'northwind',
    'name': 'Northwind Studio',
    'contact': 'Freya Holt',
    'email': 'freya@northwind.example',
    'address': '9 Kiln Lane, Oakfield',
    'termsDays': 30,
  },
  {
    'id': 'calder',
    'name': 'Calder Freight',
    'contact': 'Tomas Reyes',
    'email': 'accounts@calder.example',
    'address': 'Dock 7, Calder',
    'termsDays': 30,
  },
  {'id': 'internal', 'name': 'Internal', 'termsDays': 14},
];

const List<Json> _projects = [
  {
    'id': 'p1',
    'name': 'Harbour website',
    'clientId': 'harbour',
    'rateCents': 9500,
    'color': 0xFF0F766E,
    'budgetHours': 120,
    'tasks': ['Design', 'Development', 'Meetings'],
  },
  {
    'id': 'p2',
    'name': 'Loyalty app',
    'clientId': 'bean',
    'rateCents': 11000,
    'color': 0xFFEA580C,
    'budgetHours': 90,
    'tasks': ['API', 'Mobile', 'Testing'],
  },
  {
    'id': 'p3',
    'name': 'Brand refresh',
    'clientId': 'northwind',
    'rateCents': 8000,
    'color': 0xFF7C3AED,
    'budgetHours': 40,
    'tasks': ['Research', 'Design', 'Reviews'],
  },
  {
    'id': 'p4',
    'name': 'Data audit',
    'clientId': 'calder',
    'rateCents': 12500,
    'color': 0xFF2563EB,
    'tasks': ['Analysis', 'Report'],
  },
  {
    'id': 'p5',
    'name': 'Admin and learning',
    'clientId': 'internal',
    'rateCents': 0,
    'color': 0xFF64748B,
    'tasks': ['Email', 'Course', 'Bookkeeping'],
  },
  {
    'id': 'p6',
    'name': 'Holiday landing page',
    'clientId': 'bean',
    'rateCents': 9000,
    'color': 0xFFDB2777,
    'archived': true,
    'tasks': ['Design'],
  },
];

/// A typical week: weekday, start hour, minutes, project, task, note.
const _pattern = [
  (1, 9.0, 95, 'p1', 'Design', 'Booking page wireframes'),
  (1, 11.0, 60, 'p1', 'Meetings', 'Weekly call with Ines'),
  (1, 13.25, 170, 'p2', 'API', 'Points endpoint and tests'),
  (1, 16.5, 40, 'p5', 'Email', ''),
  (2, 8.75, 150, 'p2', 'Mobile', 'Card scanner screen'),
  (2, 11.5, 45, 'p3', 'Reviews', 'Logo round two'),
  (2, 13.0, 200, 'p1', 'Development', 'Search and filters'),
  (3, 9.0, 185, 'p4', 'Analysis', 'Duplicate shipment records'),
  (3, 13.0, 120, 'p3', 'Design', 'Type scale and colours'),
  (3, 15.25, 65, 'p5', 'Course', 'Accessibility module'),
  (4, 9.25, 160, 'p1', 'Development', 'Payment confirmation'),
  (4, 13.0, 135, 'p2', 'Testing', 'Offline sync cases'),
  (4, 15.5, 75, 'p4', 'Report', 'Findings summary'),
  (5, 9.0, 140, 'p2', 'Mobile', 'Review fixes'),
  (5, 11.75, 55, 'p3', 'Research', 'Competitor boards'),
  (5, 13.5, 110, 'p1', 'Development', 'Bug triage'),
  (5, 15.75, 45, 'p5', 'Bookkeeping', 'Receipts and invoices'),
];

/// Eight weeks of [_pattern] with small variations, up to today.
List<TimeEntry> _entries() {
  final entries = <TimeEntry>[];
  for (var week = 0; week < 8; week++) {
    for (final (i, (weekday, hour, minutes, project, task, note))
        in _pattern.indexed) {
      // Every ninth slot stays empty so weeks differ.
      if ((i + week * 5) % 9 == 4 && week > 0) continue;
      final day = addDays(_monday, weekday - 1 - week * 7);
      if (day.isAfter(_today)) continue;
      entries.add(
        TimeEntry(
          id: 'w${week}_$i',
          projectId: week > 5 && project == 'p3' ? 'p6' : project,
          start: DateTime(day.year, day.month, day.day, 0, (hour * 60).round()),
          duration: Duration(minutes: minutes + (i * 7 + week * 11) % 25 - 10),
          task: week > 5 && project == 'p3' ? 'Design' : task,
          note: note,
          billable: note != 'Bug triage',
        ),
      );
    }
  }
  final previous = addDays(_monday, -3);
  return [
    // Overlaps the bookkeeping slot of last Friday.
    TimeEntry(
      id: 'overlap',
      projectId: 'p4',
      start: DateTime(previous.year, previous.month, previous.day, 16, 10),
      duration: const Duration(minutes: 50),
      task: 'Report',
      note: 'Call with Tomas',
    ),
    ...entries,
  ];
}

final List<Expense> _expenses = [
  for (final (i, (project, daysAgo, text, cents, billable)) in const [
    ('p1', 3, 'Stock photography licence', 4900, true),
    ('p2', 6, 'Test devices, two weeks', 13500, true),
    ('p4', 9, 'Train to Calder', 6240, true),
    ('p5', 12, 'Design book', 3200, false),
    ('p1', 20, 'Map tiles subscription', 1900, true),
    ('p3', 24, 'Printed proofs', 2850, true),
    ('p2', 38, 'Push service, one month', 2500, true),
  ].indexed)
    Expense(
      id: 'x$i',
      projectId: project,
      date: addDays(_today, -daysAgo),
      description: text,
      cents: cents,
      billable: billable,
    ),
];

/// Invoices charge whole past weeks, exactly as the app would create them.
MockSeed _build() {
  var entries = _entries();
  var expenses = _expenses;
  final invoices = <Invoice>[];
  final projects = _projects.map(projectFromJson).toList();
  for (final (clientId, weeksAgo, stage) in const [
    ('harbour', 5, InvoiceStage.paid),
    ('bean', 5, InvoiceStage.paid),
    ('calder', 6, InvoiceStage.paid),
    ('bean', 3, InvoiceStage.sent),
    ('northwind', 3, InvoiceStage.sent),
    ('harbour', 1, InvoiceStage.sent),
  ]) {
    final client = clientFromJson(
      _clients.firstWhere((c) => c['id'] == clientId),
    );
    final until = addDays(_monday, -weeksAgo * 7 - 1);
    final work = BillableWork(
      client: client,
      projects: projects,
      entries: entries,
      expenses: expenses,
      until: until,
    );
    final issued = addDays(until, 1);
    final due = addDays(issued, client.termsDays);
    final invoice = Invoice(
      id: 'i${invoices.length + 1}',
      number: 41 + invoices.length,
      clientId: clientId,
      issued: issued,
      due: due,
      lines: work.lines(Rounding.none),
      taxPercent: 20,
      stage: stage,
      paidOn: stage == InvoiceStage.paid ? addDays(issued, 9) : null,
    );
    invoices.insert(0, invoice);
    final charged = {for (final e in work.entries) e.id};
    final passedOn = {for (final e in work.expenses) e.id};
    entries = [
      for (final e in entries)
        charged.contains(e.id) ? e.copyWith(invoiceId: invoice.id) : e,
    ];
    expenses = [
      for (final e in expenses)
        passedOn.contains(e.id) ? e.copyWith(invoiceId: invoice.id) : e,
    ];
  }
  return {
    'clients': _clients,
    'projects': _projects,
    'entries': entries.map(entryToJson).toList(),
    'expenses': expenses.map(expenseToJson).toList(),
    'invoices': invoices.map(invoiceToJson).toList(),
    'submissions': [
      for (var week = 2; week < 8; week++)
        {
          'id': weekId(addDays(_monday, -week * 7)),
          'submittedAt': addDays(_monday, -week * 7 + 4).toIso8601String(),
        },
    ],
  };
}

final MockSeed mockSeed = _build();
