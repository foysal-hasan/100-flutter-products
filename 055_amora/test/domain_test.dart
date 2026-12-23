import 'package:amora/data/mappers.dart';
import 'package:amora/data/mock_seed.dart';
import 'package:amora/domain/compatibility.dart';
import 'package:amora/domain/date_plan.dart';
import 'package:amora/domain/deck.dart';
import 'package:amora/domain/message_risk.dart';
import 'package:amora/domain/own_profile.dart';
import 'package:amora/domain/profile.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 5, 20, 12);

final me = OwnProfile(
  ownerId: 'u',
  birthDate: DateTime(1994, 5, 21),
  intention: Intention.longTerm,
  interests: const ['Art', 'Books', 'Coffee', 'Film'],
  quiz: const {'rhythm': 0, 'weekend': 1, 'social': 2, 'conflict': 0},
);

Profile person(
  String id, {
  int age = 30,
  int distanceKm = 5,
  List<String> interests = const ['Art'],
  Map<String, int> quiz = const {},
  DateTime? likedYouAt,
  Decision decision = Decision.none,
  DateTime? decidedAt,
  List<ChatLine> messages = const [],
}) => Profile(
  id: id,
  name: 'Ann $id',
  age: age,
  gender: Gender.woman,
  job: 'Tester',
  home: 'Here',
  distanceKm: distanceKm,
  intention: Intention.longTerm,
  interests: interests,
  prompts: const [],
  portrait: const Portrait(),
  quiz: quiz,
  likedYouAt: likedYouAt,
  decision: decision,
  decidedAt: decidedAt,
  messages: messages,
);

DatePlan plan({
  DateStatus status = DateStatus.accepted,
  bool isMine = true,
  Duration startsIn = const Duration(days: 1),
}) => DatePlan(
  id: 'd',
  profileId: 'a',
  idea: 'Walk',
  place: 'Park',
  at: now.add(startsIn),
  isMine: isMine,
  status: status,
);

bool nobody(String id) => false;

void main() {
  group('age', () {
    test('everyone in the demo data is an adult of at least 24', () {
      final people = mockSeed['profiles']!.map(profileFromJson);
      expect(people.every((p) => p.age >= minimumAge), isTrue);
    });

    test('the birthday itself counts', () {
      final birth = DateTime(2002, 5, 20);
      expect(ageOn(birth, now), 24);
      expect(ageOn(birth, DateTime(2026, 5, 19)), 23);
      expect(validateBirthDate(birth, now), isNull);
      expect(validateBirthDate(DateTime(2002, 5, 21), now), isNotNull);
      expect(validateBirthDate(null, now), isNotNull);
      expect(validateBirthDate(DateTime(1890), now), isNotNull);
    });

    test('the deck never drops below the minimum age', () {
      final deck = deckFor(
        [person('a', age: 23)],
        const Preferences(minAge: 18),
        me,
        isBlocked: nobody,
      );
      expect(deck, isEmpty);
    });
  });

  group('matching', () {
    test('needs both likes and dates from the second one', () {
      final liked = person('a', likedYouAt: now).copyWith(
        decision: Decision.liked,
        decidedAt: () => now.add(const Duration(hours: 1)),
      );
      expect(liked.isMatch, isTrue);
      expect(liked.matchedAt, now.add(const Duration(hours: 1)));
      expect(liked.copyWith(isEnded: true).isMatch, isFalse);
      expect(person('b', decision: Decision.liked).isMatch, isFalse);
    });

    test('the deck puts the best fit first and skips blocked people', () {
      final deck = deckFor(
        [
          person('far', distanceKm: 20),
          person('near', distanceKm: 2),
          person('fit', distanceKm: 30, quiz: me.quiz),
          person('blocked', quiz: me.quiz),
          person('done', decision: Decision.passed),
          person('away', distanceKm: 41),
        ],
        const Preferences(),
        me,
        isBlocked: (id) => id == 'blocked',
      );
      expect(deck.map((p) => p.id), ['fit', 'near', 'far']);
    });

    test('likes run out per calendar day', () {
      Profile liked(int i, DateTime at) =>
          person('$i', decision: Decision.liked, decidedAt: at);
      final yesterday = now.subtract(const Duration(hours: 13));
      final people = [
        for (var i = 0; i < 9; i++) liked(i, now),
        liked(20, yesterday),
      ];
      expect(likesLeft(people.take(3), now), dailyLikes - 3);
      expect(likesLeft(people, now), 0);
      expect(likesLeft([liked(1, yesterday)], now), dailyLikes);
    });

    test('your turn when they wrote last', () {
      Profile chat({required bool isMine}) => person(
        'a',
        likedYouAt: now,
        decision: Decision.liked,
        decidedAt: now,
        messages: [ChatLine(id: '1', text: 'Hi', isMine: isMine, at: now)],
      );
      expect(chat(isMine: false).isYourTurn, isTrue);
      expect(chat(isMine: true).isYourTurn, isFalse);
    });
  });

  group('compatibility', () {
    test('needs four shared answers', () {
      expect(compatibility(me, person('a', quiz: {'rhythm': 0})), isNull);
    });

    test('equal answers and three interests give the full score', () {
      final match = compatibility(
        me,
        person(
          'a',
          quiz: me.quiz,
          interests: const ['Art', 'Books', 'Coffee', 'Film'],
        ),
      )!;
      expect(match.score, 100);
      expect(match.reasons.first, 'You share art, books, coffee and film');
      expect(match.reasons, contains('You are looking for the same thing'));
    });

    test('neighbouring answers count half, opposites nothing', () {
      final match = compatibility(
        me,
        person(
          'a',
          interests: const [],
          quiz: {'rhythm': 2, 'weekend': 0, 'social': 0, 'conflict': 0},
        ),
      )!;
      expect(match.score, 26, reason: '1.5 of 4 answers, times 70');
    });
  });

  test('a new profile knows what is missing', () {
    final blank = OwnProfile(ownerId: 'u', birthDate: DateTime(1990));
    expect(blank.completeness, 0);
    expect(blank.missing.first, 'Answer 3 more prompts');
    final better = blank.copyWith(
      job: 'Baker',
      home: 'Old Town',
      quiz: me.quiz,
      interests: me.interests,
      prompts: [
        for (final q in promptQuestions.take(3))
          PromptAnswer(question: q, text: 'Answer'),
      ],
    );
    expect(better.completeness, 1);
    expect(better.missing, isEmpty);
  });

  test('risky messages are recognised, ordinary ones are not', () {
    expect(riskOf('Could you lend me 300?'), MessageRisk.money);
    expect(riskOf('Pay in Bitcoin at www.x.com'), MessageRisk.money);
    expect(riskOf('Look at https://photos.example'), MessageRisk.link);
    expect(riskOf('Call +44 7700 900 123'), MessageRisk.contact);
    expect(riskOf('Table for 2 at 19:30 on 24 May?'), isNull);
    expect(riskOf('I am alone tonight. Come over?'), isNull);
  });

  group('dates', () {
    String? check({
      String idea = 'Walk',
      Duration startsIn = const Duration(days: 2),
      List<DatePlan> plans = const [],
    }) => validateDate(
      idea: idea,
      place: 'Park',
      at: now.add(startsIn),
      now: now,
      plans: plans,
    );

    test('need an idea, some notice and free time', () {
      expect(check(), isNull);
      expect(check(idea: ' '), isNotNull);
      expect(check(startsIn: const Duration(minutes: 119)), isNotNull);
      expect(check(startsIn: const Duration(days: 61)), isNotNull);
      final busy = [plan(startsIn: const Duration(days: 2, hours: 1))];
      expect(check(plans: busy), isNotNull);
      expect(
        check(plans: [plan(startsIn: const Duration(days: 2, hours: 2))]),
        isNull,
      );
      expect(
        check(plans: [busy.first.copyWith(status: DateStatus.cancelled)]),
        isNull,
      );
    });

    test('only the invited side answers, before it starts', () {
      final asked = plan(isMine: false, status: DateStatus.proposed);
      expect(asked.canAnswer(now), isTrue);
      expect(asked.canAnswer(asked.at), isFalse);
      expect(plan(status: DateStatus.proposed).canAnswer(now), isFalse);
    });

    test('looking back opens two hours after the start, once', () {
      final past = plan(startsIn: const Duration(hours: -2));
      expect(past.canReflect(now), isTrue);
      expect(past.canCancel(now), isFalse);
      expect(
        past.copyWith(afterglow: Afterglow.again).canReflect(now),
        isFalse,
      );
      expect(plan(startsIn: Duration.zero).canReflect(now), isFalse);
    });
  });
}
