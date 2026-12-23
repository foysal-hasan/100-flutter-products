enum TokenKind { plain, keyword, string, number, comment, call }

typedef Token = ({String text, TokenKind kind});

const _shared = {'if', 'else', 'for', 'in', 'while', 'return', 'class'};

const _keywords = <String, Set<String>>{
  'JavaScript': {
    'var', 'const', 'let', 'function', 'of', 'do', 'switch', 'case', 'break', //
    'continue', 'default', 'new', 'typeof', 'throw', 'try', 'catch', 'finally',
    'true', 'false', 'null', 'undefined', 'this', 'delete',
  },
  'Dart': {
    'var', 'final', 'const', 'late', 'void', 'async', 'await', 'true', //
    'false', 'null', 'int', 'double', 'String', 'bool', 'Future', 'List',
    'Map', 'new', 'is', 'as', 'switch', 'case', 'break',
  },
  'Python': {
    'def', 'and', 'or', 'not', 'is', 'lambda', 'None', 'True', 'False', //
    'elif', 'import', 'from', 'as', 'with', 'yield', 'pass', 'break',
  },
  'SQL': {
    'SELECT', 'FROM', 'WHERE', 'GROUP', 'BY', 'HAVING', 'LEFT', 'JOIN', //
    'ON', 'ORDER', 'AS', 'COUNT', 'IS', 'NULL', 'LIMIT', 'DESC', 'ASC', 'AND',
    'OR', 'INSERT', 'UPDATE', 'DELETE',
  },
};

const _comments = {'Python': r'#[^\n]*', 'SQL': r'--[^\n]*'};

final _patterns = <String, RegExp>{};

RegExp _patternFor(String language) => _patterns[language] ??= RegExp(
  '(?<comment>${_comments[language] ?? r'//[^\n]*|/\*[\s\S]*?\*/'})'
  r'''|(?<string>'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"|`(?:\\.|[^`\\])*`)'''
  r'|(?<number>\b\d+(?:\.\d+)?\b)|(?<word>[A-Za-z_$][\w$]*)',
);

/// Splits [code] into coloured tokens. Joining the texts restores the source.
List<Token> tokenize(String code, {String language = 'JavaScript'}) {
  final keywords = _keywords[language] ?? const <String>{};
  final tokens = <Token>[];
  var end = 0;
  for (final m in _patternFor(language).allMatches(code)) {
    if (m.start > end) {
      tokens.add((text: code.substring(end, m.start), kind: TokenKind.plain));
    }
    final text = m[0]!;
    final kind = m.namedGroup('comment') != null
        ? TokenKind.comment
        : m.namedGroup('string') != null
        ? TokenKind.string
        : m.namedGroup('number') != null
        ? TokenKind.number
        : _shared.contains(text) || keywords.contains(text)
        ? TokenKind.keyword
        : m.end < code.length && code[m.end] == '('
        ? TokenKind.call
        : TokenKind.plain;
    tokens.add((text: text, kind: kind));
    end = m.end;
  }
  if (end < code.length) {
    tokens.add((text: code.substring(end), kind: TokenKind.plain));
  }
  return tokens;
}
