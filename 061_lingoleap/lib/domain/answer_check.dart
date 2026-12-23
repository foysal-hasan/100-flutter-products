/// How a typed or assembled answer compares with the expected one.
enum Grade {
  exact,

  /// Right letters, missing or wrong accent marks.
  accent,

  /// One slip in a longer answer.
  typo,
  wrong;

  bool get isCorrect => this != Grade.wrong;
}

const _plain = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

/// Lower case, single spaces, no punctuation.
String normaliseAnswer(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[.!?¿¡,;:"]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String stripAccents(String value) =>
    value.split('').map((c) => _plain[c] ?? c).join();

/// Compares [response] with [answer]. With [strictAccents], a missing accent is
/// a mistake. Typos are forgiven only in answers of six letters or more.
Grade gradeAnswer(
  String response,
  String answer, {
  bool strictAccents = false,
}) {
  final given = normaliseAnswer(response);
  final wanted = normaliseAnswer(answer);
  if (given.isEmpty) return Grade.wrong;
  if (given == wanted) return Grade.exact;
  final plainGiven = stripAccents(given);
  final plainWanted = stripAccents(wanted);
  if (plainGiven == plainWanted) {
    return strictAccents ? Grade.wrong : Grade.accent;
  }
  return plainWanted.length >= 6 && editDistance(plainGiven, plainWanted) == 1
      ? Grade.typo
      : Grade.wrong;
}

/// Levenshtein distance between two short strings.
int editDistance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, i);
    for (var j = 1; j <= b.length; j++) {
      final substitution = previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      final insertion = current[j - 1] + 1;
      final deletion = previous[j] + 1;
      current[j] = [
        substitution,
        insertion,
        deletion,
      ].reduce((x, y) => x < y ? x : y);
    }
    previous = current;
  }
  return previous.last;
}
