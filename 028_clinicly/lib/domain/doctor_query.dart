import 'package:clinicly/core/core.dart';

import 'doctor.dart';
import 'patient.dart';

enum DoctorSort {
  soonest('Soonest available'),
  rating('Best rated'),
  price('Lowest price');

  const DoctorSort(this.label);

  final String label;
}

/// Search, filters and ordering of the doctor list.
class DoctorQuery extends Equatable {
  const DoctorQuery({
    this.text = '',
    this.specialty,
    this.onlyVideo = false,
    this.onlySaved = false,
    this.onlyInsured = false,
    this.maxFee = 200,
    this.withinDays,
    this.language,
    this.sort = DoctorSort.soonest,
  });

  static const feeLimit = 200.0;

  final String text;
  final Specialty? specialty;
  final bool onlyVideo;
  final bool onlySaved;

  /// Only doctors who accept the patient's plan.
  final bool onlyInsured;

  /// [feeLimit] means any price.
  final double maxFee;
  final int? withinDays;
  final String? language;
  final DoctorSort sort;

  int get filterCount => [
    onlyVideo,
    onlySaved,
    onlyInsured,
    maxFee < feeLimit,
    withinDays != null,
    language != null,
  ].where((on) => on).length;

  DoctorQuery copyWith({
    String? text,
    Specialty? Function()? specialty,
    bool? onlyVideo,
    bool? onlySaved,
    bool? onlyInsured,
    double? maxFee,
    int? Function()? withinDays,
    String? Function()? language,
    DoctorSort? sort,
  }) => DoctorQuery(
    text: text ?? this.text,
    specialty: specialty == null ? this.specialty : specialty(),
    onlyVideo: onlyVideo ?? this.onlyVideo,
    onlySaved: onlySaved ?? this.onlySaved,
    onlyInsured: onlyInsured ?? this.onlyInsured,
    maxFee: maxFee ?? this.maxFee,
    withinDays: withinDays == null ? this.withinDays : withinDays(),
    language: language == null ? this.language : language(),
    sort: sort ?? this.sort,
  );

  List<Doctor> apply({
    required Iterable<Doctor> doctors,
    required String Function(Doctor doctor) clinicOf,
    required DateTime? Function(Doctor doctor) nextSlotOf,
    required double Function(Doctor doctor) ratingOf,
    required InsurancePlan plan,
    required DateTime now,
  }) {
    final needle = text.trim().toLowerCase();
    final next = {for (final d in doctors) d.id: nextSlotOf(d)};
    final limit = withinDays == null
        ? null
        : DateTime(now.year, now.month, now.day + withinDays!);
    final far = DateTime(9999);
    return doctors
        .where(
          (d) =>
              '${d.name} ${clinicOf(d)} ${d.specialty.label}'
                  .toLowerCase()
                  .contains(needle) &&
              (specialty == null || d.specialty == specialty) &&
              (!onlyVideo || d.offersVideo) &&
              (!onlySaved || d.isSaved) &&
              (!onlyInsured || d.accepts(plan)) &&
              (maxFee >= feeLimit || d.fee <= maxFee) &&
              (language == null || d.languages.contains(language)) &&
              (limit == null || (next[d.id]?.isBefore(limit) ?? false)),
        )
        .toList()
      ..sort((a, b) {
        final order = switch (sort) {
          DoctorSort.soonest => (next[a.id] ?? far).compareTo(
            next[b.id] ?? far,
          ),
          DoctorSort.rating => ratingOf(b).compareTo(ratingOf(a)),
          DoctorSort.price => a.fee.compareTo(b.fee),
        };
        return order != 0 ? order : a.name.compareTo(b.name);
      });
  }

  @override
  List<Object?> get props => [
    text,
    specialty,
    onlyVideo,
    onlySaved,
    onlyInsured,
    maxFee,
    withinDays,
    language,
    sort,
  ];
}
