import 'package:clinicly/core/core.dart';

enum RecordKind {
  summary('Visit summary'),
  prescription('Prescription'),
  lab('Lab result'),
  referral('Referral');

  const RecordKind(this.label);

  final String label;
}

/// One line of a record: a lab value with the lab's own range, or a medicine
/// with the doctor's instructions.
class RecordLine extends Equatable {
  const RecordLine({required this.label, required this.value, this.note = ''});

  final String label;
  final String value;
  final String note;

  @override
  List<Object?> get props => [label, value, note];
}

/// Document issued by a doctor. The app displays it unchanged.
class MedicalRecord extends Entity {
  const MedicalRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.patientId,
    required this.doctorId,
    required this.at,
    required this.body,
    this.appointmentId,
    this.lines = const [],
    this.referTo,
  });

  @override
  final String id;
  final RecordKind kind;
  final String title;
  final String patientId;
  final String doctorId;
  final String? appointmentId;
  final DateTime at;
  final String body;
  final List<RecordLine> lines;

  /// Specialty name a referral points to.
  final String? referTo;

  @override
  List<Object?> get props => [
    id,
    kind,
    title,
    patientId,
    doctorId,
    appointmentId,
    at,
    body,
    lines,
    referTo,
  ];
}

class CareMessage extends Entity {
  const CareMessage({
    required this.id,
    required this.doctorId,
    required this.text,
    required this.at,
    required this.isMine,
    this.isRead = true,
  });

  @override
  final String id;
  final String doctorId;
  final String text;
  final DateTime at;
  final bool isMine;
  final bool isRead;

  CareMessage read() => CareMessage(
    id: id,
    doctorId: doctorId,
    text: text,
    at: at,
    isMine: isMine,
  );

  @override
  List<Object?> get props => [id, doctorId, text, at, isMine, isRead];
}
