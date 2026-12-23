import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'words.dart';

const minPasswordLength = 8;
const maxPasswordLength = 64;

class GeneratorOptions extends Equatable {
  const GeneratorOptions({
    this.length = 18,
    this.lowercase = true,
    this.uppercase = true,
    this.digits = true,
    this.symbols = true,
    this.avoidLookalikes = false,
  });

  final int length;
  final bool lowercase;
  final bool uppercase;
  final bool digits;
  final bool symbols;
  final bool avoidLookalikes;

  static final _lookalikes = RegExp('[Il1O0o|]');

  /// Enabled character sets.
  List<String> get sets => [
    if (lowercase) 'abcdefghijklmnopqrstuvwxyz',
    if (uppercase) 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    if (digits) '0123456789',
    if (symbols) r'!@#$%^&*()-_=+[]{}|;:,.?',
  ].map((s) => avoidLookalikes ? s.replaceAll(_lookalikes, '') : s).toList();

  GeneratorOptions copyWith({
    int? length,
    bool? lowercase,
    bool? uppercase,
    bool? digits,
    bool? symbols,
    bool? avoidLookalikes,
  }) => GeneratorOptions(
    length: length ?? this.length,
    lowercase: lowercase ?? this.lowercase,
    uppercase: uppercase ?? this.uppercase,
    digits: digits ?? this.digits,
    symbols: symbols ?? this.symbols,
    avoidLookalikes: avoidLookalikes ?? this.avoidLookalikes,
  );

  @override
  List<Object?> get props => [
    length,
    lowercase,
    uppercase,
    digits,
    symbols,
    avoidLookalikes,
  ];
}

/// Generates a password from the platform's cryptographic random source.
/// Contains at least one character from every enabled set.
String generatePassword(GeneratorOptions options) {
  final random = math.Random.secure();
  final sets = options.sets;
  if (sets.isEmpty) return '';
  final pool = sets.join();
  String pick(String set) => set[random.nextInt(set.length)];
  final length = options.length.clamp(minPasswordLength, maxPasswordLength);
  final characters = [
    for (final set in sets) pick(set),
    for (var i = sets.length; i < length; i++) pick(pool),
  ]..shuffle(random);
  return characters.join();
}

class PassphraseOptions extends Equatable {
  const PassphraseOptions({
    this.words = 7,
    this.separator = '-',
    this.isCapitalised = true,
    this.hasNumber = true,
  });

  final int words;
  final String separator;
  final bool isCapitalised;
  final bool hasNumber;

  /// Real entropy: an attacker who knows the word list still has to guess
  /// every word.
  double get bits =>
      words * math.log(passphraseWords.length) / math.ln2 +
      (hasNumber ? math.log(90 * words) / math.ln2 : 0);

  PassphraseOptions copyWith({
    int? words,
    String? separator,
    bool? isCapitalised,
    bool? hasNumber,
  }) => PassphraseOptions(
    words: words ?? this.words,
    separator: separator ?? this.separator,
    isCapitalised: isCapitalised ?? this.isCapitalised,
    hasNumber: hasNumber ?? this.hasNumber,
  );

  @override
  List<Object?> get props => [words, separator, isCapitalised, hasNumber];
}

/// Random words from a fixed list, optionally with a two-digit number after
/// one of them.
String generatePassphrase(PassphraseOptions options) {
  final random = math.Random.secure();
  final numbered = random.nextInt(options.words);
  return [
    for (var i = 0; i < options.words; i++)
      () {
        final word = passphraseWords[random.nextInt(passphraseWords.length)];
        final shown = options.isCapitalised
            ? word[0].toUpperCase() + word.substring(1)
            : word;
        return options.hasNumber && i == numbered
            ? '$shown${10 + random.nextInt(90)}'
            : shown;
      }(),
  ].join(options.separator);
}

/// Digits only, without obvious runs such as 1234 or 0000.
String generatePin(int length) {
  final random = math.Random.secure();
  while (true) {
    final digits = [for (var i = 0; i < length; i++) random.nextInt(10)];
    if (!isObviousPin(digits.join())) return digits.join();
  }
}

/// All the same digit, or counting up or down by one.
bool isObviousPin(String pin) {
  if (pin.length < 2) return true;
  final steps = {
    for (var i = 1; i < pin.length; i++)
      pin.codeUnitAt(i) - pin.codeUnitAt(i - 1),
  };
  return steps.length == 1 && steps.single.abs() <= 1;
}

enum Strength {
  weak('Weak'),
  fair('Fair'),
  good('Good'),
  strong('Strong');

  const Strength(this.label);

  final String label;
}

const _common = [
  'password',
  'qwerty',
  '123456',
  'letmein',
  'welcome',
  'admin',
  'abc123',
  'iloveyou',
  'sunflower',
  'monkey',
  'dragon',
  'football',
];

/// Estimated entropy in bits. Repeated characters and common words count
/// for little.
double entropyBits(String password) {
  if (password.isEmpty) return 0;
  var pool = 0;
  if (password.contains(RegExp('[a-z]'))) pool += 26;
  if (password.contains(RegExp('[A-Z]'))) pool += 26;
  if (password.contains(RegExp(r'\d'))) pool += 10;
  if (password.contains(RegExp(r'[^A-Za-z\d]'))) pool += 24;
  var length = math.min(password.length, password.split('').toSet().length * 2);
  final lower = password.toLowerCase();
  for (final word in _common) {
    if (lower.contains(word)) length = math.max(1, length - word.length);
  }
  return length * math.log(pool) / math.ln2;
}

/// Whether [password] is built around a word attackers try first.
bool isCommon(String password) => _common.any(password.toLowerCase().contains);

Strength strengthOf(String password) => strengthOfBits(entropyBits(password));

Strength strengthOfBits(double bits) => switch (bits) {
  < 40 => Strength.weak,
  < 60 => Strength.fair,
  < 85 => Strength.good,
  _ => Strength.strong,
};
