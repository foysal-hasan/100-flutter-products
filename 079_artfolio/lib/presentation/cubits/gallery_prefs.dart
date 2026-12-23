import 'dart:convert';

import 'package:artfolio/core/core.dart';

import '../../domain/prints.dart';

/// Persisted gallery and print preferences.
class GalleryPrefs extends Equatable {
  const GalleryPrefs({
    this.columns = 2,
    this.showLabels = true,
    this.saveAsDraft = false,
    this.useInches = false,
    this.frame = PrintFrame.oak,
    this.bio = 'Makes small pictures before breakfast.',
    this.address = '14 Alder Court, Millbrook',
    this.dismissed = const {},
  });

  factory GalleryPrefs.fromJson(Json json) => GalleryPrefs(
    columns: (json['columns'] as num).toInt(),
    showLabels: json['showLabels'] as bool,
    saveAsDraft: json['saveAsDraft'] as bool,
    useInches: json['useInches'] as bool,
    frame: PrintFrame.values.byName(json['frame'] as String),
    bio: json['bio'] as String,
    address: json['address'] as String,
    dismissed: (json['dismissed'] as List<dynamic>).cast<String>().toSet(),
  );

  /// Gallery columns on a phone: one, two or three.
  final int columns;

  /// Title and artist under each work in the gallery.
  final bool showLabels;
  final bool saveAsDraft;
  final bool useInches;

  /// Preselected frame for prints.
  final PrintFrame frame;
  final String bio;

  /// Last delivery address.
  final String address;
  final Set<String> dismissed;

  Json toJson() => {
    'columns': columns,
    'showLabels': showLabels,
    'saveAsDraft': saveAsDraft,
    'useInches': useInches,
    'frame': frame.name,
    'bio': bio,
    'address': address,
    'dismissed': dismissed.toList(),
  };

  GalleryPrefs copyWith({
    int? columns,
    bool? showLabels,
    bool? saveAsDraft,
    bool? useInches,
    PrintFrame? frame,
    String? bio,
    String? address,
    Set<String>? dismissed,
  }) => GalleryPrefs(
    columns: columns ?? this.columns,
    showLabels: showLabels ?? this.showLabels,
    saveAsDraft: saveAsDraft ?? this.saveAsDraft,
    useInches: useInches ?? this.useInches,
    frame: frame ?? this.frame,
    bio: bio ?? this.bio,
    address: address ?? this.address,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    columns,
    showLabels,
    saveAsDraft,
    useInches,
    frame,
    bio,
    address,
    dismissed,
  ];
}

class GalleryPrefsCubit extends Cubit<GalleryPrefs> {
  GalleryPrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.galleryPrefs';

  static GalleryPrefs _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    return stored == null
        ? const GalleryPrefs()
        : GalleryPrefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(GalleryPrefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      _key(_services),
      jsonEncode(prefs.toJson()),
    );
  }

  void dismiss(Iterable<String> alerts) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...alerts}));

  void restore(String alert) =>
      save(state.copyWith(dismissed: {...state.dismissed}..remove(alert)));
}
