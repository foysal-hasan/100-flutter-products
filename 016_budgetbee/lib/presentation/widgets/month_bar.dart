import 'package:budgetbee/core/core.dart';

import '../../domain/money.dart';
import '../cubits/month_cubit.dart';

/// Steps through budget months, one month ahead at most.
class MonthBar extends StatelessWidget {
  const MonthBar({super.key, required this.first});

  final DateTime? first;

  @override
  Widget build(BuildContext context) {
    final month = context.watch<MonthCubit>().state;
    final cubit = context.read<MonthCubit>();
    final last = addMonths(monthOf(DateTime.now()), 1);
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: first != null && month.isAfter(first!)
              ? () => cubit.show(addMonths(month, -1))
              : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            Fmt.pattern('MMMM y', month),
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: month.isBefore(last)
              ? () => cubit.show(addMonths(month, 1))
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
