import 'package:medimate/core/core.dart';

import '../../domain/dose.dart';
import '../../domain/dose_book.dart';
import '../../domain/medication.dart';

/// Keeps dose logs, refills and stock consistent.
class DoseActions {
  DoseActions(BuildContext context)
    : _medications = context.read<CollectionCubit<Medication>>(),
      _logs = context.read<CollectionCubit<DoseLog>>(),
      _refills = context.read<CollectionCubit<Refill>>();

  final CollectionCubit<Medication> _medications;
  final CollectionCubit<DoseLog> _logs;
  final CollectionCubit<Refill> _refills;

  /// Records a planned dose. Doses of earlier days default to their planned
  /// time, today's to the current time.
  Future<DoseLog?> record(
    PlannedDose dose,
    DoseStatus status, {
    DateTime? at,
    String note = '',
  }) async {
    final now = DateTime.now();
    final log = DoseLog(
      id: newId(),
      medicationId: dose.medication.id,
      day: dose.day,
      minutes: dose.minutes,
      status: status,
      at: at ?? (dose.day.isSameDay(now) ? now : dose.at),
      quantity: dose.medication.quantity,
      note: note,
    );
    return await _save(log) ? log : null;
  }

  Future<DoseLog?> logAsNeeded(
    Medication med, {
    required DateTime at,
    String note = '',
  }) async {
    final log = DoseLog(
      id: newId(),
      medicationId: med.id,
      day: at.dateOnly,
      minutes: at.hour * 60 + at.minute,
      status: DoseStatus.taken,
      at: at,
      quantity: med.quantity,
      note: note,
    );
    return await _save(log) ? log : null;
  }

  Future<bool> _save(DoseLog log) async {
    final saved = await _logs.add(log);
    if (saved && log.isTaken) {
      await _adjustStock(log.medicationId, -log.quantity);
    }
    return saved;
  }

  Future<void> undo(DoseLog log) async {
    final removed = await _logs.remove(log.id);
    if (removed && log.isTaken) {
      await _adjustStock(log.medicationId, log.quantity);
    }
  }

  Future<void> refill(Refill refill) async {
    if (await _refills.add(refill)) {
      await _adjustStock(refill.medicationId, refill.quantity);
    }
  }

  Future<void> undoRefill(Refill refill) async {
    if (await _refills.remove(refill.id)) {
      await _adjustStock(refill.medicationId, -refill.quantity);
    }
  }

  Future<void> _adjustStock(String id, double change) async {
    final med = _medications.byId(id);
    if (med == null) return;
    await _medications.update(med.withStock(med.stock + change));
  }
}
