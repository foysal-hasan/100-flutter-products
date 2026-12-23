import 'package:dio/dio.dart';
import 'package:codekata/data/mock_seed.dart';
import 'package:codekata/data/mappers.dart';
import 'package:codekata/domain/challenge.dart';
import 'package:codekata/domain/kata.dart';
import 'package:codekata/domain/runtime/runner.dart';

import 'support/test_app.dart';

/// Joined console output, or the error.
String _run(String code) {
  final output = runCode(code);
  return output.error == null ? output.console.join('\n') : '${output.error}';
}

List<T> _seeded<T extends Entity>(
  String collection,
  RestRepository<T> Function(ApiClient) repository,
) {
  final read = repository(ApiClient(Dio())).fromJson;
  return mockSeed[collection]!.map(read).toList();
}

void main() {
  group('language', () {
    for (final (name, code, expected) in [
      ('arithmetic and precedence', 'console.log(2 + 3 * 4 ** 2 - 1)', '49'),
      ('integers print without a point', 'console.log(6 / 2, 7 / 2)', '3 3.5'),
      ('float quirks', 'console.log(0.1 + 0.2)', '0.30000000000000004'),
      ('remainder keeps the sign', 'console.log(-7 % 3, 7 % -3)', '-1 1'),
      ('string joining', "console.log('5' + 1, '5' - 1)", '51 4'),
      (
        'loose and strict equality',
        "console.log(1 == '1', 1 === '1')",
        'true false',
      ),
      ('typeof', 'console.log(typeof null, typeof nope)', 'object undefined'),
      ('nullish and or', "console.log(0 ?? 5, 0 || 5, '' || 'x')", '0 5 x'),
      (
        'template literals',
        'const n = 2; console.log(`\${n} + \${n * 2}`)',
        '2 + 4',
      ),
      ('ternary chain', "console.log(3 > 5 ? 'a' : 3 > 2 ? 'b' : 'c')", 'b'),
      ('bitwise', 'console.log(5 & 3, 5 | 3, 1 << 4, -1 >>> 28)', '1 7 16 15'),
      ('optional chaining', 'const o = null; console.log(o?.a)', 'undefined'),
      ('swap', 'let a = 1, b = 2;\n[a, b] = [b, a];\nconsole.log(a, b)', '2 1'),
      (
        'destructuring',
        'const { x, y: [first] = [9] } = { x: 1 }; console.log(x, first)',
        '1 9',
      ),
      (
        'closures get their own loop variable',
        'const f = []; for (const i of [0, 1, 2]) f.push(() => i);\nconsole.log(f.map(g => g()))',
        '[0, 1, 2]',
      ),
      (
        'var is shared by the loop',
        'const f = []; for (var i = 0; i < 3; i++) f.push(() => i);\nconsole.log(f.map(g => g()))',
        '[3, 3, 3]',
      ),
      (
        'functions are hoisted',
        'console.log(twice(4)); function twice(n) { return n * 2 }',
        '8',
      ),
      (
        'break, continue and do while',
        'let s = ""; for (let i = 0; i < 9; i++) { if (i % 2) continue; if (i > 6) break; s += i }\nlet n = 0; do { n++ } while (n < 3)\nconsole.log(s, n)',
        '0246 3',
      ),
      (
        'switch falls through until break',
        "let r = ''; switch (2) { case 1: r += 'a'; case 2: r += 'b'; case 3: r += 'c'; break; default: r += 'd' }\nconsole.log(r)",
        'bc',
      ),
      (
        'try, catch and finally',
        "try { throw new Error('no') } catch (e) { console.log(e.message) } finally { console.log('end') }",
        'no\nend',
      ),
      (
        'spread and rest',
        'const f = (a, ...rest) => rest.length; console.log(f(...[1, 2, 3]), { ...{ a: 1 }, b: 2 })',
        '2 { a: 1, b: 2 }',
      ),
    ]) {
      test(name, () => expect(_run(code), expected));
    }
  });

  group('library', () {
    for (final (name, code, expected) in [
      (
        'default sort compares text',
        'console.log([1, 10, 2].sort())',
        '[1, 10, 2]',
      ),
      (
        'sort with a comparator is stable',
        "console.log(['bb', 'a', 'cc', 'd'].sort((a, b) => a.length - b.length).join())",
        'a,d,bb,cc',
      ),
      (
        'slice and splice',
        'const a = [1, 2, 3, 4]; a.splice(1, 2, 9); console.log(a, a.slice(-1))',
        '[1, 9, 4] [4]',
      ),
      (
        'reduce without a start on empty',
        '[].reduce((a, b) => a)',
        'TypeError: Reduce of an empty array needs a start value',
      ),
      (
        'split into letters',
        "console.log('abc'.split('').reverse().join('-'))",
        'c-b-a',
      ),
      (
        'map and set',
        "const m = new Map([['a', 1]]); m.set('b', 2); console.log(m.size, m.get('b'), [...new Set([1, 1, 2])])",
        '2 2 [1, 2]',
      ),
      (
        'objects',
        'console.log(Object.entries({ a: 1 }), Object.keys({ b: 2 }))',
        "[['a', 1]] ['b']",
      ),
      (
        'numbers',
        "console.log(parseInt('42px'), (3.14159).toFixed(2), Number('x'), (255).toString(16))",
        '42 3.14 NaN ff',
      ),
      (
        'json',
        "console.log(JSON.stringify({ a: [1, 'x', null] }))",
        '{"a":[1,"x",null]}',
      ),
      (
        'rounding',
        'console.log(Math.round(2.5), Math.round(-2.5), Math.max())',
        '3 -2 -Infinity',
      ),
    ]) {
      test(name, () => expect(_run(code), expected));
    }
  });

  group('errors', () {
    test('carry the line', () {
      expect(runCode('let a = 1;\n\nb + a;').error?.line, 3);
      expect(runCode('let a = 1;\nlet b = (2;').error?.line, 2);
      expect(runCode("const s = 'open;\n").error?.line, 1);
    });

    test('explain themselves', () {
      expect(_run('const a = 1; a = 2;'), contains('constant a'));
      expect(_run('let a; let a;'), contains('already declared'));
      expect(_run('null.length'), contains("Cannot read 'length' of null"));
      expect(_run('const o = {}; o.go();'), contains('go is not a function'));
      expect(_run('class A {}'), contains('not available'));
    });

    test('stop endless loops and runaway recursion', () {
      expect(_run('while (true) {}'), contains('endless loop'));
      expect(_run('const f = () => f(); f();'), contains('base case'));
      expect(_run("let s = 'x'; while (true) s += s;"), contains('too large'));
      expect(
        _run('while (true) { try { while (true) {} } catch (e) {} }'),
        contains('endless loop'),
      );
    });
  });

  group('content', () {
    final challenges = _seeded('challenges', challengeRepository);

    for (final c in challenges) {
      test('${c.title}: the reference passes and the starter does not', () {
        final report = runTests(c.solution, c);
        expect(
          report.isSolved,
          isTrue,
          reason: '${report.error ?? report.cases.where((r) => !r.passed)}',
        );
        expect(runTests(c.starter, c).isSolved, isFalse);
      });
    }

    test('stored attempts match their state', () {
      for (final a in _seeded('attempts', attemptRepository)) {
        final challenge = challenges.firstWhere((c) => c.id == a.id);
        expect(runTests(a.code, challenge).isSolved, a.isSolved, reason: a.id);
      }
    });

    test('every concept and snippet runs', () {
      for (final code in [
        for (final c in _seeded('concepts', conceptRepository)) c.code,
        for (final s in _seeded('snippets', snippetRepository)) s.code,
      ]) {
        final output = runCode(code);
        expect(output.error, isNull, reason: code);
        expect(output.console, isNotEmpty);
      }
    });

    test('questions have distinct options', () {
      for (final Kata k in _seeded('questions', questionRepository)) {
        expect(k.options.toSet(), hasLength(k.options.length), reason: k.id);
      }
    });
  });

  test('tests cannot influence each other', () {
    const challenge = Challenge(
      id: 'c',
      title: '',
      topic: '',
      difficulty: Difficulty.basic,
      description: '',
      functionName: 'next',
      starter: '',
      tests: [TestCase([], 1), TestCase([], 1)],
      hints: [],
      solution: '',
      lesson: '',
    );
    expect(
      runTests('let n = 0; function next() { return ++n; }', challenge).passed,
      2,
    );
    expect(runTests('let x = 1;', challenge).error, contains('called next'));
  });
}
