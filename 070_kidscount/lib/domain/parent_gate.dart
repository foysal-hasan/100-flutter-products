import 'dart:math';

/// A task that young children cannot solve, asked before anything meant for
/// adults. Three wrong answers pause it.
class ParentGate {
  ParentGate(this._random, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    _renew();
  }

  final Random _random;
  final DateTime Function() _clock;
  late int first;
  late int second;
  int _mistakes = 0;
  DateTime? _lockedUntil;

  static const pause = Duration(seconds: 30);

  void _renew() {
    first = 6 + _random.nextInt(4);
    second = 6 + _random.nextInt(4);
  }

  /// Seconds until another try is allowed.
  int get secondsLocked {
    final until = _lockedUntil;
    if (until == null) return 0;
    final left = until.difference(_clock());
    return left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
  }

  /// Checks [answer]. A wrong one brings a new task.
  bool open(int answer) {
    if (secondsLocked > 0) return false;
    if (answer == first * second) return true;
    _mistakes++;
    if (_mistakes % 3 == 0) _lockedUntil = _clock().add(pause);
    _renew();
    return false;
  }
}
