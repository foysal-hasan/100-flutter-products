import 'package:clinicly/core/core.dart';

import 'patient.dart';

enum Specialty {
  general('General'),
  cardiology('Heart'),
  dermatology('Skin'),
  pediatrics('Children'),
  dentistry('Dental'),
  neurology('Brain');

  const Specialty(this.label);

  final String label;
}

class Clinic extends Entity {
  const Clinic({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.access,
  });

  @override
  final String id;
  final String name;
  final String address;
  final String phone;

  /// Entrance, parking and transport notes.
  final String access;

  @override
  List<Object?> get props => [id, name, address, phone, access];
}

/// Opening block of one weekday, in minutes after midnight.
class WorkingBlock extends Equatable {
  const WorkingBlock(this.weekday, this.from, this.to);

  /// 1 is Monday.
  final int weekday;
  final int from;
  final int to;

  @override
  List<Object?> get props => [weekday, from, to];
}

class Doctor extends Entity {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.clinicId,
    required this.rating,
    required this.reviewCount,
    required this.years,
    required this.fee,
    required this.bio,
    required this.hours,
    this.languages = const ['English'],
    this.plans = const [],
    this.offersVideo = false,
    this.isSaved = false,
  });

  @override
  final String id;
  final String name;
  final Specialty specialty;
  final String clinicId;

  /// Average before the reviews written in this app.
  final double rating;
  final int reviewCount;
  final int years;

  /// Price of a standard consultation.
  final double fee;
  final String bio;
  final List<WorkingBlock> hours;
  final List<String> languages;

  /// Insurance plans billed directly.
  final List<InsurancePlan> plans;
  final bool offersVideo;
  final bool isSaved;

  bool accepts(InsurancePlan plan) => plans.contains(plan);

  Doctor withSaved({required bool isSaved}) => Doctor(
    id: id,
    name: name,
    specialty: specialty,
    clinicId: clinicId,
    rating: rating,
    reviewCount: reviewCount,
    years: years,
    fee: fee,
    bio: bio,
    hours: hours,
    languages: languages,
    plans: plans,
    offersVideo: offersVideo,
    isSaved: isSaved,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    specialty,
    clinicId,
    rating,
    reviewCount,
    years,
    fee,
    bio,
    hours,
    languages,
    plans,
    offersVideo,
    isSaved,
  ];
}

class Review extends Entity {
  const Review({
    required this.id,
    required this.doctorId,
    required this.author,
    required this.rating,
    required this.text,
    required this.at,
    this.appointmentId,
  });

  @override
  final String id;
  final String doctorId;
  final String author;
  final int rating;
  final String text;
  final DateTime at;

  /// Set on reviews written in this app after a visit.
  final String? appointmentId;

  @override
  List<Object?> get props => [
    id,
    doctorId,
    author,
    rating,
    text,
    at,
    appointmentId,
  ];
}

/// Average and count including the reviews written in this app.
({double rating, int count}) ratingOf(Doctor doctor, Iterable<Review> reviews) {
  final own = reviews.where(
    (r) => r.doctorId == doctor.id && r.appointmentId != null,
  );
  final count = doctor.reviewCount + own.length;
  if (count == 0) return (rating: 0, count: 0);
  final sum = own.fold<double>(
    doctor.rating * doctor.reviewCount,
    (s, r) => s + r.rating,
  );
  return (rating: sum / count, count: count);
}
