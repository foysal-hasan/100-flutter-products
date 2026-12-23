import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/billing.dart';
import '../../domain/doctor.dart';

/// Visit changes that also touch billing.
class VisitActions {
  VisitActions(BuildContext context)
    : _visits = context.read<CollectionCubit<Appointment>>(),
      _bills = context.read<CollectionCubit<Bill>>();

  final CollectionCubit<Appointment> _visits;
  final CollectionCubit<Bill> _bills;

  /// Cancels [visit] and bills the late fee when it applies.
  Future<bool> cancel(Appointment visit, Doctor doctor) async {
    final now = DateTime.now();
    final fee = cancellationFee(visit, doctor, now);
    final saved = await _visits.update(visit.copyWith(isCancelled: true));
    if (saved && fee > 0) {
      await _bills.add(
        Bill(
          id: newId(),
          appointmentId: visit.id,
          title: 'Late cancellation, ${doctor.name}',
          total: fee,
          covered: 0,
          issuedAt: now,
        ),
      );
    }
    return saved;
  }
}
