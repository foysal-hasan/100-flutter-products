import 'package:petpals/core/core.dart';

enum ApplicationStage {
  received('Received', 'The shelter has your application.'),
  visitOffered('Pick a visit', 'The shelter wants to meet you. Choose a time.'),
  visitBooked('Visit booked', 'Bring everyone who lives with you.'),
  approved('Approved', 'The visit went well. You can bring your pet home.'),
  adopted('Home', 'Welcome to the family.'),
  withdrawn('Withdrawn', 'You took this application back.');

  const ApplicationStage(this.label, this.hint);

  final String label;
  final String hint;

  bool get isOpen => index < adopted.index;
}

/// Shelters answer after this long.
const reviewTime = Duration(hours: 24);

/// A visit takes this long; the shelter decides right after.
const visitLength = Duration(hours: 1);

const maxOpenApplications = 2;

class AdoptionApplication extends Entity {
  const AdoptionApplication({
    required this.id,
    required this.petId,
    required this.applicant,
    required this.phone,
    required this.home,
    required this.reason,
    required this.sentAt,
    this.visitAt,
    this.closedAt,
    this.isAdopted = false,
  });

  @override
  final String id;
  final String petId;
  final String applicant;
  final String phone;
  final String home;
  final String reason;
  final DateTime sentAt;
  final DateTime? visitAt;

  /// Set when the application was withdrawn or the pet moved in.
  final DateTime? closedAt;
  final bool isAdopted;

  ApplicationStage stage(DateTime now) {
    if (isAdopted) return ApplicationStage.adopted;
    if (closedAt != null) return ApplicationStage.withdrawn;
    if (visitAt != null) {
      return now.isBefore(visitAt!.add(visitLength))
          ? ApplicationStage.visitBooked
          : ApplicationStage.approved;
    }
    return now.difference(sentAt) >= reviewTime
        ? ApplicationStage.visitOffered
        : ApplicationStage.received;
  }

  AdoptionApplication copyWith({
    DateTime? Function()? visitAt,
    DateTime? Function()? closedAt,
    bool? isAdopted,
  }) => AdoptionApplication(
    id: id,
    petId: petId,
    applicant: applicant,
    phone: phone,
    home: home,
    reason: reason,
    sentAt: sentAt,
    visitAt: visitAt == null ? this.visitAt : visitAt(),
    closedAt: closedAt == null ? this.closedAt : closedAt(),
    isAdopted: isAdopted ?? this.isAdopted,
  );

  @override
  List<Object?> get props => [
    id,
    petId,
    applicant,
    phone,
    home,
    reason,
    sentAt,
    visitAt,
    closedAt,
    isAdopted,
  ];
}

/// Null when the user may apply for [petId].
String? applyProblem(
  String petId,
  Iterable<AdoptionApplication> all,
  DateTime now,
) {
  final open = all.where((a) => a.stage(now).isOpen);
  if (open.any((a) => a.petId == petId)) return 'You have already applied';
  return open.length >= maxOpenApplications
      ? 'You can have $maxOpenApplications open applications'
      : null;
}

/// Visiting times for the next five open days: 10:00, 14:00 and 16:30. The
/// shelters rest on Mondays, and nothing is offered on the same day.
List<DateTime> visitSlots(DateTime now, {Iterable<DateTime> taken = const []}) {
  final slots = <DateTime>[];
  var days = 0;
  for (var offset = 1; days < 5; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    if (day.weekday == DateTime.monday) continue;
    days++;
    for (final (hour, minute) in const [(10, 0), (14, 0), (16, 30)]) {
      final slot = DateTime(day.year, day.month, day.day, hour, minute);
      if (!taken.contains(slot)) slots.add(slot);
    }
  }
  return slots;
}

/// Visits can move or be called off until two hours before.
bool canChangeVisit(AdoptionApplication application, DateTime now) =>
    application.stage(now) == ApplicationStage.visitBooked &&
    application.visitAt!.difference(now) >= const Duration(hours: 2);
