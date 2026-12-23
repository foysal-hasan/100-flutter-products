import 'package:museo/core/core.dart';

class GuideSettings extends Equatable {
  const GuideSettings({
    this.stepFree = false,
    this.autoSeen = true,
    this.largeText = false,
    this.speed = 1,
    this.readInbox = const {},
  });

  /// Routes use the lift and never the stairs.
  final bool stepFree;

  /// Stamps the passport when a narration ends.
  final bool autoSeen;

  /// Bigger stories and transcripts.
  final bool largeText;

  /// Narration speed at launch.
  final double speed;
  final Set<String> readInbox;

  GuideSettings copyWith({
    bool? stepFree,
    bool? autoSeen,
    bool? largeText,
    double? speed,
    Set<String>? readInbox,
  }) => GuideSettings(
    stepFree: stepFree ?? this.stepFree,
    autoSeen: autoSeen ?? this.autoSeen,
    largeText: largeText ?? this.largeText,
    speed: speed ?? this.speed,
    readInbox: readInbox ?? this.readInbox,
  );

  @override
  List<Object?> get props => [stepFree, autoSeen, largeText, speed, readInbox];
}

/// Persisted guide preferences and inbox read state.
class SettingsCubit extends Cubit<GuideSettings> {
  SettingsCubit(this._services) : super(restore(_services));

  final AppServices _services;

  static GuideSettings restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    const fallback = GuideSettings();
    return GuideSettings(
      stepFree: p.getBool('$n.stepFree') ?? fallback.stepFree,
      autoSeen: p.getBool('$n.autoSeen') ?? fallback.autoSeen,
      largeText: p.getBool('$n.largeText') ?? fallback.largeText,
      speed: p.getDouble('$n.speed') ?? fallback.speed,
      readInbox: (p.getStringList('$n.readInbox') ?? const []).toSet(),
    );
  }

  void change(GuideSettings next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setBool('$n.stepFree', next.stepFree)
      ..setBool('$n.autoSeen', next.autoSeen)
      ..setBool('$n.largeText', next.largeText)
      ..setDouble('$n.speed', next.speed)
      ..setStringList('$n.readInbox', next.readInbox.toList());
  }

  void markRead(Iterable<String> ids) =>
      change(state.copyWith(readInbox: {...state.readInbox, ...ids}));
}
