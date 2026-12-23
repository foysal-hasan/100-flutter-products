import 'package:amora/core/core.dart';

/// Amora is for adults; nobody younger can join or appear.
const minimumAge = 24;
const maximumAge = 70;

enum Gender {
  woman('Woman', 'Women'),
  man('Man', 'Men'),
  nonbinary('Non-binary', 'Non-binary people');

  const Gender(this.label, this.plural);

  final String label;
  final String plural;
}

enum Intention {
  longTerm('A long-term relationship'),
  openToSee('See where it goes'),
  slowly('Friendship first');

  const Intention(this.label);

  final String label;
}

enum Decision { none, liked, passed }

const interestOptions = [
  'Art',
  'Books',
  'Climbing',
  'Coffee',
  'Cooking',
  'Cycling',
  'Dancing',
  'Dogs',
  'Film',
  'Gardening',
  'Hiking',
  'Live music',
  'Museums',
  'Swimming',
  'Travel',
];

const promptQuestions = [
  'A perfect Sunday',
  'I am weirdly good at',
  'We will get along if',
  'The way to win me over is',
  'Something I am learning',
  'My most useless skill',
  'I will never say no to',
  'A small thing that makes my day',
];

class PromptAnswer extends Equatable {
  const PromptAnswer({required this.question, required this.text});

  static const maxLength = 140;

  final String question;
  final String text;

  @override
  List<Object?> get props => [question, text];
}

/// Appearance of an illustrated, faceless portrait. Values index palettes.
class Portrait extends Equatable {
  const Portrait({
    this.skin = 0,
    this.hair = 0,
    this.style = 0,
    this.top = 0,
    this.backdrop = 0,
  });

  final int skin;
  final int hair;
  final int style;
  final int top;
  final int backdrop;

  Portrait copyWith({
    int? skin,
    int? hair,
    int? style,
    int? top,
    int? backdrop,
  }) => Portrait(
    skin: skin ?? this.skin,
    hair: hair ?? this.hair,
    style: style ?? this.style,
    top: top ?? this.top,
    backdrop: backdrop ?? this.backdrop,
  );

  @override
  List<Object?> get props => [skin, hair, style, top, backdrop];
}

class ChatLine extends Equatable {
  const ChatLine({
    required this.id,
    required this.text,
    required this.isMine,
    required this.at,
    this.isRead = true,
    this.dateId,
  });

  final String id;
  final String text;
  final bool isMine;
  final DateTime at;
  final bool isRead;

  /// Set when the message carries a date proposal.
  final String? dateId;

  ChatLine asRead() =>
      ChatLine(id: id, text: text, isMine: isMine, at: at, dateId: dateId);

  @override
  List<Object?> get props => [id, text, isMine, at, isRead, dateId];
}

/// Somebody else on Amora, with everything between them and the user.
class Profile extends Entity {
  const Profile({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.job,
    required this.home,
    required this.distanceKm,
    required this.intention,
    required this.interests,
    required this.prompts,
    required this.portrait,
    this.quiz = const {},
    this.isVerified = false,
    this.likedYouAt,
    this.likedYouNote = '',
    this.likedYourPrompt,
    this.decision = Decision.none,
    this.decidedAt,
    this.yourNote = '',
    this.isEnded = false,
    this.messages = const [],
  });

  @override
  final String id;
  final String name;
  final int age;
  final Gender gender;
  final String job;
  final String home;
  final int distanceKm;
  final Intention intention;
  final List<String> interests;
  final List<PromptAnswer> prompts;
  final Portrait portrait;

  /// Question id to chosen option.
  final Map<String, int> quiz;
  final bool isVerified;

  /// When they liked the user; null when they have not.
  final DateTime? likedYouAt;
  final String likedYouNote;

  /// Question of the user's prompt they reacted to.
  final String? likedYourPrompt;
  final Decision decision;
  final DateTime? decidedAt;
  final String yourNote;

  /// Unmatched by either side.
  final bool isEnded;

  /// Oldest first.
  final List<ChatLine> messages;

  String get firstName => name.split(' ').first;
  bool get likesYou => likedYouAt != null;
  bool get isMatch => likesYou && decision == Decision.liked && !isEnded;

  /// The moment the second like arrived.
  DateTime? get matchedAt {
    if (!isMatch || decidedAt == null) return null;
    return decidedAt!.isAfter(likedYouAt!) ? decidedAt : likedYouAt;
  }

  int get unread => messages.where((m) => !m.isMine && !m.isRead).length;

  /// They wrote last and wait for an answer.
  bool get isYourTurn =>
      isMatch && messages.isNotEmpty && !messages.last.isMine;

  Profile copyWith({
    DateTime? likedYouAt,
    Decision? decision,
    DateTime? Function()? decidedAt,
    String? yourNote,
    bool? isEnded,
    List<ChatLine>? messages,
  }) => Profile(
    id: id,
    name: name,
    age: age,
    gender: gender,
    job: job,
    home: home,
    distanceKm: distanceKm,
    intention: intention,
    interests: interests,
    prompts: prompts,
    portrait: portrait,
    quiz: quiz,
    isVerified: isVerified,
    likedYouAt: likedYouAt ?? this.likedYouAt,
    likedYouNote: likedYouNote,
    likedYourPrompt: likedYourPrompt,
    decision: decision ?? this.decision,
    decidedAt: decidedAt == null ? this.decidedAt : decidedAt(),
    yourNote: yourNote ?? this.yourNote,
    isEnded: isEnded ?? this.isEnded,
    messages: messages ?? this.messages,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    age,
    gender,
    job,
    home,
    distanceKm,
    intention,
    interests,
    prompts,
    portrait,
    quiz,
    isVerified,
    likedYouAt,
    likedYouNote,
    likedYourPrompt,
    decision,
    decidedAt,
    yourNote,
    isEnded,
    messages,
  ];
}
