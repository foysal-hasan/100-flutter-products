import 'package:hirely/core/core.dart';

enum InterviewKind {
  phone('Phone', Icons.call_outlined),
  video('Video', Icons.videocam_outlined),
  onsite('On site', Icons.apartment_rounded);

  const InterviewKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

const prepTasks = [
  'Read the job post again',
  'Research the company',
  'Prepare three stories about past work',
  'Write down questions to ask',
  'Check the call link or the route',
];

class Interview extends Entity {
  const Interview({
    required this.id,
    required this.applicationId,
    required this.kind,
    required this.start,
    required this.minutes,
    required this.place,
    this.done = const {},
  });

  @override
  final String id;
  final String applicationId;
  final InterviewKind kind;
  final DateTime start;
  final int minutes;

  /// Address, phone number or call link.
  final String place;

  /// Indexes of finished [prepTasks].
  final Set<int> done;

  DateTime get end => start.add(Duration(minutes: minutes));
  bool isPast(DateTime now) => end.isBefore(now);

  /// Back-to-back interviews do not overlap.
  bool overlaps(Interview other) =>
      id != other.id && start.isBefore(other.end) && other.start.isBefore(end);

  Interview toggle(int task) => Interview(
    id: id,
    applicationId: applicationId,
    kind: kind,
    start: start,
    minutes: minutes,
    place: place,
    done: done.contains(task) ? done.difference({task}) : {...done, task},
  );

  @override
  List<Object?> get props => [
    id,
    applicationId,
    kind,
    start,
    minutes,
    place,
    done,
  ];
}
