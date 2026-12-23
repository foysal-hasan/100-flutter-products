import 'values.dart';

enum TokenType { number, string, template, name, keyword, symbol, end }

class SourceToken {
  const SourceToken(
    this.type,
    this.text,
    this.line, {
    this.breakBefore = false,
    this.parts = const [],
  });

  final TokenType type;

  /// Symbol or name, or the decoded value of a string.
  final String text;
  final int line;

  /// A line break separates it from the previous token.
  final bool breakBefore;

  /// Alternating text and expression source of a template literal.
  final List<String> parts;

  bool isSymbol(String s) => type == TokenType.symbol && text == s;
  bool isKeyword(String s) => type == TokenType.keyword && text == s;
}

const _keywords = {
  'break', 'case', 'catch', 'class', 'const', 'continue', 'default', 'do', //
  'else', 'false', 'finally', 'for', 'function', 'if', 'in', 'instanceof',
  'let', 'new', 'null', 'return', 'switch', 'this', 'throw', 'true', 'try',
  'typeof', 'undefined', 'var', 'while', 'delete', 'async', 'await', 'yield',
  'import', 'export',
};

/// Longest first, so that `===` wins over `==`.
const _symbols = [
  '>>>', '...', '===', '!==', '**=', '||=', '&&=', '??=', //
  '=>', '==', '!=', '<=', '>=', '&&', '||', '??', '?.', '++', '--', '+=',
  '-=', '*=', '/=', '%=', '**', '<<', '>>',
  '{', '}', '(', ')', '[', ']', ';', ',', '<', '>', '+', '-', '*', '/', '%',
  '&', '|', '^', '!', '~', '?', ':', '=', '.',
];

final _number = RegExp(r'0[xX][0-9a-fA-F]+|(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?');
final _name = RegExp(r'[A-Za-z_$][\w$]*');

List<SourceToken> scan(String source, {int firstLine = 1}) {
  final tokens = <SourceToken>[];
  var i = 0;
  var line = firstLine;
  var broke = false;
  void add(TokenType type, String text, {List<String> parts = const []}) {
    tokens.add(SourceToken(type, text, line, breakBefore: broke, parts: parts));
    broke = false;
  }

  while (i < source.length) {
    final c = source[i];
    if (c == '\n') {
      line++;
      broke = true;
      i++;
    } else if (c.trim().isEmpty) {
      i++;
    } else if (source.startsWith('//', i)) {
      final end = source.indexOf('\n', i);
      i = end < 0 ? source.length : end;
    } else if (source.startsWith('/*', i)) {
      final end = source.indexOf('*/', i + 2);
      if (end < 0) throw JsError.syntax('This comment is never closed', line);
      line += '\n'.allMatches(source.substring(i, end)).length;
      i = end + 2;
    } else if (c == "'" || c == '"') {
      final (text, next) = _readString(source, i, line);
      add(TokenType.string, text);
      i = next;
    } else if (c == '`') {
      final (parts, next) = _readTemplate(source, i, line);
      add(TokenType.template, '', parts: parts);
      line += '\n'.allMatches(source.substring(i, next)).length;
      i = next;
    } else if (_number.matchAsPrefix(source, i) case final m?) {
      add(TokenType.number, m[0]!);
      i = m.end;
    } else if (_name.matchAsPrefix(source, i) case final m?) {
      add(_keywords.contains(m[0]) ? TokenType.keyword : TokenType.name, m[0]!);
      i = m.end;
    } else {
      final symbol = _symbols.where((s) => source.startsWith(s, i)).firstOrNull;
      if (symbol == null) {
        throw JsError.syntax('Unexpected character "$c"', line);
      }
      add(TokenType.symbol, symbol);
      i += symbol.length;
    }
  }
  add(TokenType.end, 'end of code');
  return tokens;
}

const _escapes = {'n': '\n', 't': '\t', 'r': '\r', '0': '\x00'};

(String, int) _readString(String source, int start, int line) {
  final quote = source[start];
  final out = StringBuffer();
  var i = start + 1;
  while (i < source.length && source[i] != quote) {
    if (source[i] == '\n') break;
    if (source[i] == r'\' && i + 1 < source.length) {
      i++;
      out.write(_escapes[source[i]] ?? source[i]);
    } else {
      out.write(source[i]);
    }
    i++;
  }
  if (i >= source.length || source[i] != quote) {
    throw JsError.syntax('This string is never closed', line);
  }
  return (out.toString(), i + 1);
}

(List<String>, int) _readTemplate(String source, int start, int line) {
  final parts = <String>[];
  var text = StringBuffer();
  var i = start + 1;
  while (i < source.length && source[i] != '`') {
    if (source[i] == r'\' && i + 1 < source.length) {
      i++;
      text.write(_escapes[source[i]] ?? source[i]);
      i++;
    } else if (source.startsWith(r'${', i)) {
      var depth = 1;
      final from = i + 2;
      i = from;
      while (i < source.length && depth > 0) {
        if (source[i] == '{') depth++;
        if (source[i] == '}') depth--;
        i++;
      }
      parts
        ..add(text.toString())
        ..add(source.substring(from, i > from ? i - 1 : from));
      text = StringBuffer();
    } else {
      text.write(source[i]);
      i++;
    }
  }
  if (i >= source.length) {
    throw JsError.syntax('This template string is never closed', line);
  }
  return (parts..add(text.toString()), i + 1);
}
