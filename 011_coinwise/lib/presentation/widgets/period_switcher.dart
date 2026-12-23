import 'package:coinwise/core/core.dart';

import '../../domain/period.dart';
import '../books_context.dart';
import '../cubits/period_cubit.dart';

extension PeriodLabel on Period {
  /// `December 2026`, or `25 Nov - 24 Dec` when it does not start on the 1st.
  String get label => start.day == 1
      ? Fmt.pattern('MMMM y', start)
      : '${Fmt.dayMonth(start)} - '
            '${Fmt.dayMonth(DateTime(end.year, end.month, end.day - 1))}';

  String get shortLabel => Fmt.pattern('MMM', start);
}

class PeriodSwitcher extends StatelessWidget {
  const PeriodSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PeriodCubit>();
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: cubit.back,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            context.watchPeriod().label,
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: cubit.state < 0 ? cubit.forward : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
