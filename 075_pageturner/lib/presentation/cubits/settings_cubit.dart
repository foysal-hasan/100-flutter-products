import 'package:pageturner/core/core.dart';

enum PageTheme {
  paper('Paper', Color(0xFFFFFFFF), Color(0xFF22201D)),
  sepia('Sepia', Color(0xFFF6EBD7), Color(0xFF3F2D1C)),
  dusk('Dusk', Color(0xFF3A3F47), Color(0xFFE4E1DA)),
  night('Night', Color(0xFF121316), Color(0xFFC9C5BD));

  const PageTheme(this.label, this.background, this.ink);

  final String label;
  final Color background;
  final Color ink;
}

enum PageFont {
  serif('Serif', 'PlayfairDisplay'),
  sans('Sans', 'DMSans');

  const PageFont(this.label, this.family);

  final String label;
  final String family;
}

class ReaderSettings extends Equatable {
  const ReaderSettings({
    this.theme = PageTheme.sepia,
    this.font = PageFont.serif,
    this.fontSize = 19,
    this.lineHeight = 1.6,
    this.margin = 26,
    this.nightAfterNine = false,
    this.dailyGoal = 20,
    this.yearlyGoal = 12,
  });

  final PageTheme theme;
  final PageFont font;
  final double fontSize;
  final double lineHeight;
  final double margin;

  /// Uses [PageTheme.night] from nine in the evening to six in the morning.
  final bool nightAfterNine;

  /// Minutes per day.
  final int dailyGoal;

  /// Books per year.
  final int yearlyGoal;

  PageTheme themeAt(DateTime now) =>
      nightAfterNine && (now.hour >= 21 || now.hour < 6)
      ? PageTheme.night
      : theme;

  TextStyle get textStyle => TextStyle(
    fontFamily: font.family,
    fontSize: fontSize,
    height: lineHeight,
    fontWeight: FontWeight.w400,
  );

  ReaderSettings copyWith({
    PageTheme? theme,
    PageFont? font,
    double? fontSize,
    double? lineHeight,
    double? margin,
    bool? nightAfterNine,
    int? dailyGoal,
    int? yearlyGoal,
  }) => ReaderSettings(
    theme: theme ?? this.theme,
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    lineHeight: lineHeight ?? this.lineHeight,
    margin: margin ?? this.margin,
    nightAfterNine: nightAfterNine ?? this.nightAfterNine,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    yearlyGoal: yearlyGoal ?? this.yearlyGoal,
  );

  @override
  List<Object?> get props => [
    theme,
    font,
    fontSize,
    lineHeight,
    margin,
    nightAfterNine,
    dailyGoal,
    yearlyGoal,
  ];
}

/// Page appearance and goals, persisted on the device.
class SettingsCubit extends Cubit<ReaderSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static ReaderSettings _restore(AppServices s) {
    final p = s.preferences;
    String key(String name) => '${s.namespace}.reader.$name';
    const d = ReaderSettings();
    return ReaderSettings(
      theme: PageTheme.values.asNameMap()[p.getString(key('theme'))] ?? d.theme,
      font: PageFont.values.asNameMap()[p.getString(key('font'))] ?? d.font,
      fontSize: p.getDouble(key('fontSize')) ?? d.fontSize,
      lineHeight: p.getDouble(key('lineHeight')) ?? d.lineHeight,
      margin: p.getDouble(key('margin')) ?? d.margin,
      nightAfterNine: p.getBool(key('autoNight')) ?? d.nightAfterNine,
      dailyGoal: p.getInt(key('minutes')) ?? d.dailyGoal,
      yearlyGoal: p.getInt(key('books')) ?? d.yearlyGoal,
    );
  }

  void save(ReaderSettings next) {
    emit(next);
    String key(String name) => '${_services.namespace}.reader.$name';
    _services.preferences
      ..setString(key('theme'), next.theme.name)
      ..setString(key('font'), next.font.name)
      ..setDouble(key('fontSize'), next.fontSize)
      ..setDouble(key('lineHeight'), next.lineHeight)
      ..setDouble(key('margin'), next.margin)
      ..setBool(key('autoNight'), next.nightAfterNine)
      ..setInt(key('minutes'), next.dailyGoal)
      ..setInt(key('books'), next.yearlyGoal);
  }
}
