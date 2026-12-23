import 'dart:math';

import 'package:lingoleap/core/core.dart';

import '../../domain/exercise.dart';
import 'chunky.dart';

/// Two columns to pair up. Reports the ids of words that were confused.
class MatchBoard extends StatefulWidget {
  const MatchBoard({super.key, required this.exercise, required this.onDone});

  final Exercise exercise;
  final ValueChanged<Set<String>> onDone;

  @override
  State<MatchBoard> createState() => _MatchBoardState();
}

class _MatchBoardState extends State<MatchBoard> {
  late final List<int> _right = List<int>.generate(
    widget.exercise.pairs.length,
    (i) => i,
  )..shuffle(Random(widget.exercise.prompt.length + _pairs.length));
  final Set<int> _solved = {};
  final Set<String> _confused = {};
  int? _spanish;
  int? _english;
  (int, int)? _missed;

  List<(String, String)> get _pairs => widget.exercise.pairs;

  void _pick({int? spanish, int? english}) {
    setState(() {
      _missed = null;
      _spanish = spanish ?? _spanish;
      _english = english ?? _english;
      final left = _spanish;
      final right = _english;
      if (left == null || right == null) return;
      if (left == right) {
        _solved.add(left);
      } else {
        _missed = (left, right);
        _confused.add(widget.exercise.wordIds[left]);
      }
      _spanish = _english = null;
    });
    if (_solved.length == _pairs.length) widget.onDone(_confused);
  }

  OptionTone _tone(int pair, {required bool isSpanish}) {
    if (_solved.contains(pair)) return OptionTone.right;
    if ((isSpanish ? _missed?.$1 : _missed?.$2) == pair) {
      return OptionTone.wrong;
    }
    return (isSpanish ? _spanish : _english) == pair
        ? OptionTone.selected
        : OptionTone.idle;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _missed == null
            ? widget.exercise.prompt
            : 'Not a pair. Have another look.',
        style: context.text.bodyLarge?.copyWith(
          color: _missed == null
              ? context.colors.onSurfaceVariant
              : context.colors.error,
        ),
      ),
      const SizedBox(height: 18),
      for (var row = 0; row < _pairs.length; row++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: OptionTile(
                  label: _pairs[row].$1,
                  tone: _tone(row, isSpanish: true),
                  onTap: _solved.contains(row)
                      ? null
                      : () => _pick(spanish: row),
                ),
              ),
              Expanded(
                child: OptionTile(
                  label: _pairs[_right[row]].$2,
                  tone: _tone(_right[row], isSpanish: false),
                  onTap: _solved.contains(_right[row])
                      ? null
                      : () => _pick(english: _right[row]),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
