import 'package:staffly/core/core.dart';

import '../../domain/leave_request.dart';
import '../../domain/time_entry.dart';

Color departmentColor(String department) => switch (department) {
  'Engineering' => const Color(0xFF7C3AED),
  'Design' => const Color(0xFFDB2777),
  'Sales' => const Color(0xFFD97706),
  'Operations' => const Color(0xFF0D9488),
  _ => const Color(0xFF2563EB),
};

extension LeaveStatusColor on LeaveStatus {
  Color get color => switch (this) {
    LeaveStatus.pending => const Color(0xFFD97706),
    LeaveStatus.approved => const Color(0xFF059669),
    LeaveStatus.rejected => const Color(0xFFDC2626),
    LeaveStatus.cancelled => const Color(0xFF64748B),
  };
}

extension LeaveTypeColor on LeaveType {
  Color get color => switch (this) {
    LeaveType.annual => const Color(0xFF7C3AED),
    LeaveType.sick => const Color(0xFFDC2626),
    LeaveType.parental => const Color(0xFF0D9488),
    LeaveType.unpaid => const Color(0xFF64748B),
  };
}

extension PresenceColor on Presence {
  Color get color => switch (this) {
    Presence.office => const Color(0xFF059669),
    Presence.remote => const Color(0xFF2563EB),
    Presence.away => const Color(0xFFD97706),
    Presence.done || Presence.notStarted => const Color(0xFF94A3B8),
  };
}

String leaveRange(LeaveRequest r) => r.start.isSameDay(r.end)
    ? '${Fmt.weekday(r.start)}${r.halfDay ? ', half day' : ''}'
    : '${Fmt.weekday(r.start)} – ${Fmt.weekday(r.end)}';
