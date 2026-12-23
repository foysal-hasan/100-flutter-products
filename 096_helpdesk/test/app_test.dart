import 'package:helpdesk/app.dart';
import 'package:helpdesk/data/mappers.dart';
import 'package:helpdesk/data/mock_seed.dart';
import 'package:helpdesk/domain/alerts.dart';
import 'package:helpdesk/domain/library.dart';
import 'package:helpdesk/domain/people.dart';
import 'package:helpdesk/domain/report.dart';
import 'package:helpdesk/domain/sla.dart';
import 'package:helpdesk/domain/ticket.dart';
import 'package:helpdesk/domain/ticket_actions.dart';
import 'package:helpdesk/domain/ticket_view.dart';

import 'support/test_app.dart';

// A Monday.
final _start = DateTime(2026, 1, 5, 8);

DateTime _after(num hours) =>
    _start.add(Duration(minutes: (hours * 60).round()));

Ticket _ticket({
  String id = '1',
  Priority priority = Priority.urgent,
  String customerId = 'c1',
  String assigneeId = '',
  Topic topic = Topic.technical,
}) => Ticket(
  id: id,
  subject: 'Printer jams',
  customerId: customerId,
  priority: priority,
  assigneeId: assigneeId,
  topic: topic,
  createdAt: _start,
  messages: [
    Message(
      authorId: customerId,
      body: 'It jams',
      sentAt: _start,
      kind: MessageKind.customer,
    ),
  ],
);

SlaStatus _sla(Ticket t, DateTime now) =>
    SlaStatus(t, SlaPolicy.of(t.priority, SlaPolicy.defaults), now);

void main() {
  smokeTest(
    name: 'helpdesk',
    seed: mockSeed,
    app: (s) => HelpDeskApp(services: s),
  );

  group('SLA', () {
    test('counts down, warns and breaches', () {
      final t = _ticket();
      expect(_sla(t, _after(1)).left, const Duration(hours: 3));
      expect(_sla(t, _after(1)).state, SlaState.onTrack);
      expect(_sla(t, _after(3)).state, SlaState.atRisk);
      expect(_sla(t, _after(5)).state, SlaState.breached);
      expect(_sla(t, _after(2)).responseMissed, isTrue);
    });

    test('waiting on the customer stops the clock', () {
      final pending = _ticket().changeStatus(
        TicketStatus.pending,
        meId,
        _after(1),
      );
      expect(_sla(pending, _after(20)).left, const Duration(hours: 3));
      expect(_sla(pending, _after(20)).state, SlaState.paused);
      final resumed = pending.post(
        'Still broken',
        MessageKind.customer,
        'c1',
        _after(20),
      );
      expect(resumed.status, TicketStatus.open);
      expect(_sla(resumed, _after(22)).left, const Duration(hours: 1));
    });

    test('office hours skip nights and weekends', () {
      final friday = DateTime(2026, 1, 9, 17);
      final monday = DateTime(2026, 1, 12, 10);
      expect(OfficeHours.between(friday, monday), const Duration(hours: 2));
      expect(OfficeHours.between(monday, friday), Duration.zero);
    });

    test('reopening clears the solved time and rating', () {
      final solved = _ticket()
          .changeStatus(TicketStatus.solved, meId, _after(1))
          .rate(5, 'c1', _after(2));
      expect(_sla(solved, _after(90)).state, SlaState.met);
      final reopened = solved.changeStatus(TicketStatus.open, meId, _after(3));
      expect(reopened.solvedAt, isNull);
      expect(reopened.rating, isNull);
      expect(reopened.events.last.text, contains('reopened'));
    });
  });

  group('assignment', () {
    const tech = Agent(id: 'x', name: 'X', team: Topic.technical, capacity: 1);
    const other = Agent(id: 'y', name: 'Y', team: Topic.billing);

    test('prefers the owning team, then anyone with room', () {
      expect(suggestAgent([], [other, tech], Topic.technical), tech);
      expect(
        suggestAgent(
          [_ticket(assigneeId: 'x')],
          [other, tech],
          Topic.technical,
        ),
        other,
      );
      expect(
        suggestAgent([], [tech.copyWith(online: false)], Topic.technical),
        isNull,
      );
    });

    test('agents only take free tickets or release their own', () {
      expect(canAssign(Role.agent, _ticket(), meId), isTrue);
      expect(canAssign(Role.agent, _ticket(), 'x'), isFalse);
      expect(canAssign(Role.agent, _ticket(assigneeId: 'x'), meId), isFalse);
      expect(canAssign(Role.agent, _ticket(assigneeId: meId), ''), isTrue);
      expect(canAssign(Role.lead, _ticket(assigneeId: 'x'), meId), isTrue);
    });
  });

  test('merging joins conversations of one customer', () {
    final a = _ticket(id: '1');
    final b = _ticket(id: '2').post('Hi', MessageKind.reply, meId, _after(1));
    expect(mergeProblem(a, a), isNotNull);
    expect(mergeProblem(a, _ticket(id: '3', customerId: 'c2')), isNotNull);
    final (source, target) = mergeTickets(a, b, meId, _after(2));
    expect(source.isSolved, isTrue);
    expect(source.mergedInto, '2');
    expect(target.messages, hasLength(3));
    expect(target.messages.last.kind, MessageKind.reply);
    expect(mergeProblem(source, target), 'Already merged');
  });

  test('views filter, search and hide merged tickets', () {
    final free = _ticket(id: '7');
    final mine = _ticket(id: '8', assigneeId: meId, priority: Priority.low);
    final merged = _ticket(id: '9').copyWith(mergedInto: '7');
    List<String> ids(TicketView v, [String query = '']) => v
        .apply(
          [mine, free, merged],
          SlaPolicy.defaults,
          _after(1),
          query: query,
          customerText: (_) => 'Loomcraft',
        )
        .map((t) => t.id)
        .toList();
    expect(ids(TicketView.builtIn[0]), ['7', '8']);
    expect(ids(TicketView.builtIn[1]), ['8']);
    expect(ids(TicketView.builtIn[2]), ['7']);
    expect(ids(TicketView.builtIn[0], '#9'), ['9']);
    expect(ids(TicketView.builtIn[1], 'loomcraft'), ['8']);
  });

  test('macros fill known fields and report unknown ones', () {
    const macro = Macro(id: 'm', title: 't', body: 'Hi {customer}, {ticket}');
    expect(
      macro.render(customer: 'Ana Lund', ticket: '12', agent: 'Bo'),
      'Hi Ana, #12',
    );
    expect(Macro.unknownPlaceholders('{agent} {name}'), ['{name}']);
  });

  test('report covers the period and CSV neutralises formulas', () {
    final solved = _ticket(assigneeId: meId)
        .post('Fixed', MessageKind.reply, meId, _after(0.5))
        .changeStatus(TicketStatus.solved, meId, _after(2))
        .rate(4, 'c1', _after(2));
    final late = _ticket(
      id: '2',
    ).changeStatus(TicketStatus.solved, meId, _after(9));
    final report = Report([solved, late], SlaPolicy.defaults, _after(10));
    expect(report.compliance(), 0.5);
    expect(report.compliance(Priority.low), isNull);
    expect(report.satisfaction, 4);
    expect(report.medianFirstReply, const Duration(minutes: 30));
    expect(report.volume.last, (DateTime(2026, 1, 5), 2, 2));
    final csv = ticketsToCsv(
      [_ticket().copyWith(subject: '=HYPERLINK("x")')],
      (_) => 'Ana',
      (_) => '',
    );
    expect(csv, contains('"\'=HYPERLINK(""x"")"'));
  });

  test('alerts cover my deadlines and unowned urgent work', () {
    final kinds = deskAlerts(
      [
        _ticket(assigneeId: meId),
        _ticket(id: '2'),
        _ticket(id: '3', priority: Priority.low),
      ],
      SlaPolicy.defaults,
      _after(6),
    ).map((a) => a.kind);
    expect(kinds, unorderedEquals([AlertKind.breach, AlertKind.unassigned]));
  });

  test('tickets survive a JSON round trip', () {
    final t = _ticket()
        .changeStatus(TicketStatus.pending, meId, _after(1))
        .copyWith(tags: ['a']);
    expect(ticketFromJson(ticketToJson(t)), t);
  });

  Future<void> start(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'helpdesk',
    seed: mockSeed,
    app: (s) => HelpDeskApp(services: s),
  );

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('replying sets the ticket to pending', (tester) async {
    await start(tester);
    await tester.tap(find.textContaining('Checkout fails').first);
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('composer')),
      'Fixed on our side',
    );
    await tester.tap(find.byTooltip('Send'));
    await settle(tester);
    expect(find.text('Pending'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Fixed on our side'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Fixed on our side'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('solving can be undone', (tester) async {
    await start(tester);
    await tester.tap(find.textContaining('Checkout fails').first);
    await settle(tester);
    await tester.tap(find.byTooltip('Solve'));
    await settle(tester);
    expect(find.byTooltip('Reopen'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.byTooltip('Solve'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('searching for nothing offers to clear', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await settle(tester);
    expect(find.text('No matching tickets'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await settle(tester);
    expect(find.textContaining('Cannot reset'), findsOneWidget);
    await finish(tester);
  });
}
