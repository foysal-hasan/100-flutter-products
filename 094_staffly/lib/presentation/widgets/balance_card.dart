import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/leave_rules.dart';
import '../cubits/people_desk.dart';
import '../pages/leave_form_page.dart';
import 'blocks.dart';

/// Annual leave of one employee as a segmented bar.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    this.employeeId = currentEmployeeId,
    this.year,
    this.showAction = true,
  });

  final String employeeId;
  final int? year;

  /// Offers a new request on the user's own card.
  final bool showAction;

  @override
  Widget build(BuildContext context) {
    final employee = context.employee(employeeId);
    if (employee == null) return const SizedBox.shrink();
    final year = this.year ?? DateTime.now().year;
    final balance = leaveBalance(
      employee,
      context.leave,
      context.holidays,
      year,
    );
    final parts = [
      (balance.used, context.colors.primary, 'Approved'),
      (balance.pending, const Color(0xFFF59E0B), 'Pending'),
      (
        balance.available.clamp(0.0, double.infinity),
        context.colors.outlineVariant,
        'Free',
      ),
    ];
    final isMe = employeeId == currentEmployeeId;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatDays(balance.available)} left',
                      style: context.text.titleLarge,
                    ),
                    Muted('of ${formatDays(balance.entitled)} in $year'),
                  ],
                ),
              ),
              if (isMe && showAction)
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 42),
                  ),
                  onPressed: () => context.push<void>(const LeaveFormPage()),
                  child: const Text('Request'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Row(
              spacing: 2,
              children: [
                for (final (days, color, _) in parts)
                  if (days > 0)
                    Expanded(
                      flex: (days * 2).round(),
                      child: Container(height: 10, color: color),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final (days, color, label) in parts)
                if (days > 0) Legend('$label ${formatDays(days)}', color),
            ],
          ),
        ],
      ),
    );
  }
}
