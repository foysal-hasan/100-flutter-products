/// Source of the current time. Tests replace [now] to make rules that depend
/// on opening hours, deadlines and tracking deterministic.
abstract final class Clock {
  static DateTime Function() now = DateTime.now;
}
