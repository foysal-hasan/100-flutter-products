import 'package:inkpad/app.dart';
import 'package:inkpad/data/mock_seed.dart';
import 'package:inkpad/domain/journal.dart';
import 'package:inkpad/domain/markup.dart';
import 'package:inkpad/domain/note.dart';
import 'package:inkpad/domain/note_query.dart';
import 'package:inkpad/domain/text_editing.dart';

import 'package:inkpad/presentation/widgets/markup_controller.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 3, 10, 12);

Note _note(
  String id, {
  String title = '',
  String body = '',
  List<String> labels = const [],
  bool pinned = false,
  NoteStatus status = NoteStatus.active,
  Reminder? reminder,
  DateTime? journalDay,
  DateTime? trashedAt,
  DateTime? updatedAt,
}) => Note(
  id: id,
  title: title,
  body: body,
  labels: labels,
  pinned: pinned,
  status: status,
  reminder: reminder,
  journalDay: journalDay,
  trashedAt: trashedAt,
  createdAt: _now,
  updatedAt: updatedAt ?? _now,
);

void main() {
  smokeTest(
    name: 'inkpad',
    seed: mockSeed,
    app: (s) => InkpadApp(services: s),
  );

  group('notes', () {
    test('archiving drops the pin, trashing also drops the reminder', () {
      final note = _note('1', pinned: true, reminder: Reminder(_now));
      final archived = note.moveTo(NoteStatus.archived, _now);
      expect(archived.pinned, isFalse);
      expect(archived.reminder, isNotNull);
      final trashed = note.moveTo(NoteStatus.trashed, _now);
      expect(trashed.reminder, isNull);
      expect(trashed.trashedAt, _now);
      expect(trashed.moveTo(NoteStatus.active, _now).trashedAt, isNull);
    });

    test('a version is kept per writing session, not per save', () {
      final first = _note('1', title: 'A', body: 'one').edited(
        title: 'A',
        body: 'two',
        now: _now.add(const Duration(hours: 1)),
      );
      expect(first.versions.single.body, 'one');
      final second = first.edited(
        title: 'A',
        body: 'three',
        now: _now.add(const Duration(minutes: 63)),
      );
      expect(second.versions.length, 1);
      expect(second.edited(title: 'A', body: 'three', now: _now), second);
    });

    test('restoring a version keeps the replaced text', () {
      final note = _note(
        '1',
        body: 'one',
      ).edited(title: '', body: 'two', now: _now.add(const Duration(hours: 1)));
      final restored = note.restored(note.versions.first, _now);
      expect(restored.body, 'one');
      expect(restored.versions.first.body, 'two');
    });

    test('trash expires after the retention period', () {
      final old = _note(
        'old',
        status: NoteStatus.trashed,
        trashedAt: _now.subtract(const Duration(days: 30)),
      );
      final fresh = _note(
        'fresh',
        status: NoteStatus.trashed,
        trashedAt: _now.subtract(const Duration(days: 29)),
      );
      expect(expiredTrash([old, fresh, _note('x')], _now, 30), [old]);
      expect(fresh.daysUntilPurge(_now, 30), 1);
      expect(fresh.daysUntilPurge(_now, 7), 0);
    });

    test('untitled notes use their first line without markup', () {
      expect(_note('1', body: '\n- [ ] Buy milk').displayTitle, 'Buy milk');
      expect(_note('1').displayTitle, 'Untitled note');
      expect(_note('1', body: "It's 5 km, isn't it?").words, 5);
    });

    test('repeating reminders skip missed occurrences', () {
      final weekly = Reminder(
        DateTime(2026, 2, 20, 9),
        repeat: ReminderRepeat.weekly,
      );
      expect(weekly.next(_now)!.at, DateTime(2026, 3, 13, 9));
      expect(Reminder(_now).next(_now), isNull);
    });
  });

  group('markup', () {
    const body = '# Trip\n- [ ] Pack\n- [x] Book\n1. First\n> Quote\n---\nEnd';

    test('recognises every block', () {
      expect(parseBlocks(body).map((b) => b.type), [
        BlockType.heading,
        BlockType.check,
        BlockType.check,
        BlockType.numbered,
        BlockType.quote,
        BlockType.rule,
        BlockType.paragraph,
      ]);
      expect(checklistProgress(body), (done: 1, total: 2));
    });

    test('toggles only the tapped item', () {
      expect(toggleCheck(body, 1), contains('- [x] Pack'));
      expect(toggleCheck(body, 2), contains('- [ ] Book'));
      expect(toggleCheck(body, 0), body);
    });

    test('splits inline styles and links', () {
      final spans = parseInline('Go **now** to [[Lisbon]] *soon*');
      expect(spans.map((s) => s.style), [
        SpanStyle.plain,
        SpanStyle.bold,
        SpanStyle.plain,
        SpanStyle.link,
        SpanStyle.plain,
        SpanStyle.italic,
      ]);
      expect(plainText('- **a** [[b]]'), 'a b');
    });

    test('links resolve without case, give backlinks and follow renames', () {
      final target = _note('t', title: 'Lisbon');
      final source = _note('s', body: 'See [[lisbon]].');
      final trashed = _note(
        'x',
        body: '[[Lisbon]]',
        status: NoteStatus.trashed,
      );
      expect(resolveLink('LISBON', [source, target]), target);
      expect(backlinks(target, [source, target, trashed]), [source]);
      expect(
        renameLinks([source, target], 'Lisbon', 'Porto').single.body,
        'See [[Porto]].',
      );
      expect(renameLinks([source], '', 'Porto'), isEmpty);
    });
  });

  group('text editing', () {
    test('wrapping twice removes the marks again', () {
      const start = (text: 'make it bold', start: 8, end: 12);
      final bold = wrapSelection(start, '**');
      expect(bold.text, 'make it **bold**');
      expect(wrapSelection(bold, '**'), start);
    });

    test('line prefixes replace each other and toggle off', () {
      const start = (text: 'one\n- two', start: 0, end: 9);
      final checks = toggleLinePrefix(start, '- [ ] ');
      expect(checks.text, '- [ ] one\n- [ ] two');
      expect(toggleLinePrefix(checks, '- [ ] ').text, 'one\ntwo');
    });

    test('lists continue on a new line and end on an empty item', () {
      final next = continueList('- [x] a', (
        text: '- [x] a\n',
        start: 8,
        end: 8,
      ));
      expect(next!.text, '- [x] a\n- [ ] ');
      expect(
        continueList('9. a', (text: '9. a\n', start: 5, end: 5))!.text,
        '9. a\n10. ',
      );
      expect(
        continueList('- a\n- ', (text: '- a\n- \n', start: 7, end: 7))!.text,
        '- a\n',
      );
      expect(continueList('a', (text: 'a\n', start: 2, end: 2)), isNull);
    });
  });

  testWidgets('styling never changes the text being edited', (tester) async {
    const body = '## Head **b**\n- [x] *done* [[Link]]\n> q\nplain';
    final controller = MarkupController(text: body);
    addTearDown(controller.dispose);
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    final span = controller.buildTextSpan(
      context: context,
      withComposing: false,
    );
    expect(span.toPlainText(), body);
  });

  group('queries', () {
    test('title hits come first and the trash is never searched', () {
      final notes = [
        _note('body', body: 'pasta', updatedAt: _now),
        _note('title', title: 'Pasta', updatedAt: DateTime(2020)),
        _note('gone', title: 'Pasta', status: NoteStatus.trashed),
      ];
      const query = NoteQuery(text: 'PASTA', status: null);
      expect(query.apply(notes).map((n) => n.id), ['title', 'body']);
    });

    test('unfinished checklists exclude finished and plain notes', () {
      final notes = [
        _note('open', body: '- [ ] a'),
        _note('done', body: '- [x] a'),
        _note('plain', body: 'a'),
      ];
      expect(const NoteQuery(withTasks: true).apply(notes).map((n) => n.id), [
        'open',
      ]);
    });

    test('snippets centre on the match', () {
      final text = '${'word ' * 30}needle ${'word ' * 30}';
      final result = snippet(text, const ['needle']);
      expect(result, startsWith('... '));
      expect(result, contains('needle'));
      expect(snippet('', const ['x']), '');
    });

    test('renaming to an existing label merges without duplicates', () {
      final notes = [
        _note('1', labels: ['Food', 'Dinner']),
        _note('2', labels: ['Trips']),
      ];
      expect(relabel(notes, 'Food', 'Dinner').single.labels, ['Dinner']);
      expect(relabel(notes, 'Trips', null).single.labels, isEmpty);
    });

    test('reminders are grouped by time', () {
      Note at(String id, DateTime time) => _note(id, reminder: Reminder(time));
      final groups = groupReminders([
        at('late', DateTime(2026, 3, 10, 11)),
        at('today', DateTime(2026, 3, 10, 23)),
        at('week', DateTime(2026, 3, 16, 9)),
        at('later', DateTime(2026, 3, 17)),
      ], _now);
      expect(groups.map((g, n) => MapEntry(g.name, n.single.id)), {
        'overdue': 'late',
        'today': 'today',
        'week': 'week',
        'later': 'later',
      });
    });
  });

  test('journal streaks tolerate an empty today', () {
    final entries = journalEntries([
      for (final day in [9, 8, 7, 5, 4, 3, 2])
        _note('$day', body: 'x', journalDay: DateTime(2026, 3, day)),
    ]);
    expect(journalStreak(entries, _now), 3);
    expect(longestStreak(entries), 4);
    expect(journalStreak(const {}, _now), 0);
    expect(promptFor(_now), promptFor(DateTime(2026, 3, 10, 1)));
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'inkpad',
    seed: mockSeed,
    app: (s) => InkpadApp(services: s),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('renaming a note updates links that point to it', (tester) async {
    await launch(tester);
    await tester.open(find.text('Lisbon in spring'));
    await tester.tap(find.byTooltip('Edit note'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Porto in spring');
    await tester.tap(find.byTooltip('Done'));
    await settle(tester);
    expect(find.text('Porto in spring'), findsWidgets);
    await tester.open(find.text('Linked from (1)'));
    expect(find.text('Carry-on list'), findsWidgets);
    await close(tester);
  });

  testWidgets('trashes a note and brings it back', (tester) async {
    await launch(tester);
    await tester.open(find.text('Talk outline'));
    await tester.tap(find.byTooltip('Note menu'));
    await settle(tester);
    await tester.tap(find.text('Move to trash'));
    await settle(tester);
    expect(find.text('Talk outline'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Talk outline'), findsOneWidget);
    await close(tester);
  });

  testWidgets('writes a journal entry for today', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Journal'));
    await settle(tester);
    expect(find.text('4'), findsWidgets);
    await tester.tap(find.text('Write today'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'A quiet, good day.');
    await tester.tap(find.byTooltip('Done'));
    await settle(tester);
    expect(find.text('Continue writing'), findsOneWidget);
    await close(tester);
  });
}
