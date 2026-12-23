import 'package:moodlight/core/core.dart';

/// Colours of the five moods, lowest to highest.
enum MoodPalette {
  blush('Blush', [0xFF7C6FD6, 0xFF6BA8E5, 0xFFF2C14E, 0xFFF59A7C, 0xFFE879A0]),
  meadow('Meadow', [
    0xFF6B6F8E,
    0xFF7FA3B5,
    0xFFE3CC6D,
    0xFF9BC46A,
    0xFF4DAE84,
  ]),

  /// Distinguishable with the common kinds of colour blindness.
  contrast('Contrast', [
    0xFF5B4B9A,
    0xFF3F8FC4,
    0xFFBFC4C9,
    0xFFF0B429,
    0xFFE4632D,
  ]);

  const MoodPalette(this.label, this.colors);

  final String label;
  final List<int> colors;
}

class MoodPrefs extends Equatable {
  const MoodPrefs({
    this.palette = MoodPalette.blush,
    this.tracksEnergy = true,
    this.tracksSleep = true,
    this.showsPrompt = true,
    this.momentsSeenAt,
  });

  final MoodPalette palette;
  final bool tracksEnergy;
  final bool tracksSleep;

  /// Daily writing prompt on Today.
  final bool showsPrompt;
  final DateTime? momentsSeenAt;

  @override
  List<Object?> get props => [
    palette,
    tracksEnergy,
    tracksSleep,
    showsPrompt,
    momentsSeenAt,
  ];
}

/// Product preferences, persisted on the device.
class PrefsCubit extends Cubit<MoodPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static MoodPrefs _read(AppServices services) {
    final store = services.preferences;
    String key(String name) => '${services.namespace}.$name';
    const defaults = MoodPrefs();
    return MoodPrefs(
      palette:
          MoodPalette.values.asNameMap()[store.getString(key('palette'))] ??
          defaults.palette,
      tracksEnergy: store.getBool(key('energy')) ?? defaults.tracksEnergy,
      tracksSleep: store.getBool(key('sleep')) ?? defaults.tracksSleep,
      showsPrompt: store.getBool(key('prompt')) ?? defaults.showsPrompt,
      momentsSeenAt: DateTime.tryParse(
        store.getString(key('momentsSeen')) ?? '',
      ),
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void _refresh() => emit(_read(_services));

  void setPalette(MoodPalette palette) {
    _services.preferences.setString(_key('palette'), palette.name);
    _refresh();
  }

  void setTracksEnergy({required bool enabled}) {
    _services.preferences.setBool(_key('energy'), enabled);
    _refresh();
  }

  void setTracksSleep({required bool enabled}) {
    _services.preferences.setBool(_key('sleep'), enabled);
    _refresh();
  }

  void setShowsPrompt({required bool enabled}) {
    _services.preferences.setBool(_key('prompt'), enabled);
    _refresh();
  }

  void markMomentsSeen() {
    _services.preferences.setString(
      _key('momentsSeen'),
      DateTime.now().toIso8601String(),
    );
    _refresh();
  }
}
