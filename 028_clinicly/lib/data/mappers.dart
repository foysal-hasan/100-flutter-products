import 'package:clinicly/core/core.dart';

import '../domain/appointment.dart';
import '../domain/billing.dart';
import '../domain/doctor.dart';
import '../domain/patient.dart';
import '../domain/record.dart';
import '../domain/slot_finder.dart';

double _double(Object? value) => (value! as num).toDouble();

int _int(Object? value) => (value! as num).toInt();

DateTime _date(Object? value) => DateTime.parse(value! as String);

InsurancePlan _plan(Object? value) =>
    InsurancePlan.values.asNameMap()[value] ?? InsurancePlan.none;

Clinic clinicFromJson(Json json) => Clinic(
  id: json['id'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  phone: json['phone'] as String,
  access: json['access'] as String,
);

Json clinicToJson(Clinic c) => {
  'id': c.id,
  'name': c.name,
  'address': c.address,
  'phone': c.phone,
  'access': c.access,
};

Doctor doctorFromJson(Json json) => Doctor(
  id: json['id'] as String,
  name: json['name'] as String,
  specialty: Specialty.values.byName(json['specialty'] as String),
  clinicId: json['clinicId'] as String,
  rating: _double(json['rating']),
  reviewCount: _int(json['reviewCount']),
  years: _int(json['years']),
  fee: _double(json['fee']),
  bio: json['bio'] as String,
  hours: [
    for (final block in (json['hours'] as List<dynamic>).cast<Json>())
      WorkingBlock(
        _int(block['weekday']),
        _int(block['from']),
        _int(block['to']),
      ),
  ],
  languages: (json['languages'] as List<dynamic>).cast<String>(),
  plans: [for (final p in json['plans'] as List<dynamic>) _plan(p)],
  offersVideo: json['offersVideo'] as bool,
  isSaved: json['isSaved'] as bool,
);

Json doctorToJson(Doctor d) => {
  'id': d.id,
  'name': d.name,
  'specialty': d.specialty.name,
  'clinicId': d.clinicId,
  'rating': d.rating,
  'reviewCount': d.reviewCount,
  'years': d.years,
  'fee': d.fee,
  'bio': d.bio,
  'hours': [
    for (final b in d.hours) {'weekday': b.weekday, 'from': b.from, 'to': b.to},
  ],
  'languages': d.languages,
  'plans': [for (final p in d.plans) p.name],
  'offersVideo': d.offersVideo,
  'isSaved': d.isSaved,
};

Appointment appointmentFromJson(Json json) => Appointment(
  id: json['id'] as String,
  doctorId: json['doctorId'] as String,
  patientId: json['patientId'] as String,
  start: _date(json['start']),
  type: VisitType.values.asNameMap()[json['type']] ?? VisitType.consultation,
  mode: VisitMode.values.asNameMap()[json['mode']] ?? VisitMode.clinic,
  reason: json['reason'] as String,
  isCancelled: json['isCancelled'] as bool,
  intake: json['intake'] as String?,
  wantsEarlier: json['wantsEarlier'] as bool? ?? false,
);

Json appointmentToJson(Appointment a) => {
  'id': a.id,
  'doctorId': a.doctorId,
  'patientId': a.patientId,
  'start': a.start.toIso8601String(),
  'type': a.type.name,
  'mode': a.mode.name,
  'reason': a.reason,
  'isCancelled': a.isCancelled,
  'intake': a.intake,
  'wantsEarlier': a.wantsEarlier,
};

BusyBlock busyFromJson(Json json) => BusyBlock(
  id: json['id'] as String,
  doctorId: json['doctorId'] as String,
  start: _date(json['start']),
  minutes: _int(json['minutes']),
);

Json busyToJson(BusyBlock b) => {
  'id': b.id,
  'doctorId': b.doctorId,
  'start': b.start.toIso8601String(),
  'minutes': b.minutes,
};

Patient patientFromJson(Json json) => Patient(
  id: json['id'] as String,
  name: json['name'] as String,
  relation: json['relation'] as String,
  birthDate: _date(json['birthDate']),
  plan: _plan(json['plan']),
  memberId: json['memberId'] as String? ?? '',
  allergies: json['allergies'] as String? ?? '',
  conditions: json['conditions'] as String? ?? '',
);

Json patientToJson(Patient p) => {
  'id': p.id,
  'name': p.name,
  'relation': p.relation,
  'birthDate': p.birthDate.toIso8601String(),
  'plan': p.plan.name,
  'memberId': p.memberId,
  'allergies': p.allergies,
  'conditions': p.conditions,
};

Bill billFromJson(Json json) => Bill(
  id: json['id'] as String,
  appointmentId: json['appointmentId'] as String,
  title: json['title'] as String,
  total: _double(json['total']),
  covered: _double(json['covered']),
  issuedAt: _date(json['issuedAt']),
  paidAt: json['paidAt'] == null ? null : _date(json['paidAt']),
  method: json['method'] as String?,
);

Json billToJson(Bill b) => {
  'id': b.id,
  'appointmentId': b.appointmentId,
  'title': b.title,
  'total': b.total,
  'covered': b.covered,
  'issuedAt': b.issuedAt.toIso8601String(),
  'paidAt': b.paidAt?.toIso8601String(),
  'method': b.method,
};

Review reviewFromJson(Json json) => Review(
  id: json['id'] as String,
  doctorId: json['doctorId'] as String,
  author: json['author'] as String,
  rating: _int(json['rating']),
  text: json['text'] as String,
  at: _date(json['at']),
  appointmentId: json['appointmentId'] as String?,
);

Json reviewToJson(Review r) => {
  'id': r.id,
  'doctorId': r.doctorId,
  'author': r.author,
  'rating': r.rating,
  'text': r.text,
  'at': r.at.toIso8601String(),
  'appointmentId': r.appointmentId,
};

MedicalRecord recordFromJson(Json json) => MedicalRecord(
  id: json['id'] as String,
  kind: RecordKind.values.byName(json['kind'] as String),
  title: json['title'] as String,
  patientId: json['patientId'] as String,
  doctorId: json['doctorId'] as String,
  appointmentId: json['appointmentId'] as String?,
  at: _date(json['at']),
  body: json['body'] as String,
  lines: [
    for (final line
        in (json['lines'] as List<dynamic>? ?? const []).cast<Json>())
      RecordLine(
        label: line['label'] as String,
        value: line['value'] as String,
        note: line['note'] as String? ?? '',
      ),
  ],
  referTo: json['referTo'] as String?,
);

Json recordToJson(MedicalRecord r) => {
  'id': r.id,
  'kind': r.kind.name,
  'title': r.title,
  'patientId': r.patientId,
  'doctorId': r.doctorId,
  'appointmentId': r.appointmentId,
  'at': r.at.toIso8601String(),
  'body': r.body,
  'lines': [
    for (final l in r.lines)
      {'label': l.label, 'value': l.value, 'note': l.note},
  ],
  'referTo': r.referTo,
};

CareMessage messageFromJson(Json json) => CareMessage(
  id: json['id'] as String,
  doctorId: json['doctorId'] as String,
  text: json['text'] as String,
  at: _date(json['at']),
  isMine: json['isMine'] as bool,
  isRead: json['isRead'] as bool? ?? true,
);

Json messageToJson(CareMessage m) => {
  'id': m.id,
  'doctorId': m.doctorId,
  'text': m.text,
  'at': m.at.toIso8601String(),
  'isMine': m.isMine,
  'isRead': m.isRead,
};
