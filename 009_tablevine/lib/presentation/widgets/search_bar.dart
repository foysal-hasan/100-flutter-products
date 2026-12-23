import 'package:tablevine/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/clock.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/search_cubit.dart';
import '../formatting.dart';
import 'day_strip.dart';

/// Summary of the current table search. Tapping it opens the editor.
class TableSearchBar extends StatelessWidget {
  const TableSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchCubit>().state;
    Widget part(IconData icon, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 18, color: context.colors.primary),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ),
      ],
    );
    return AppCard(
      onTap: () => context.sheet<void>((_) => const SearchSheet()),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      child: Row(
        spacing: Gap.md,
        children: [
          Expanded(
            flex: 4,
            child: part(Icons.calendar_today_rounded, dayLabel(search.day)),
          ),
          Expanded(
            flex: 3,
            child: part(Icons.schedule_rounded, Fmt.time(search.target)),
          ),
          Expanded(
            flex: 3,
            child: part(
              Icons.people_outline_rounded,
              countLabel(search.party, 'guest'),
            ),
          ),
        ],
      ),
    );
  }
}

class SearchSheet extends StatelessWidget {
  const SearchSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SearchCubit>();
    final search = cubit.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('When and how many?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.xl),
        Row(
          children: [
            Expanded(child: Text('Guests', style: context.text.titleMedium)),
            QuantityStepper(
              value: search.party,
              max: 12,
              onChanged: (v) => cubit.set(party: v),
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        DayStrip(
          days: bookingDays(Clock.now()),
          selected: search.day,
          onSelected: (d) => cubit.set(day: d),
        ),
        const SizedBox(height: Gap.lg),
        ChoiceChips<int>(
          values: PreferencesCubit.arrivalChoices,
          selected: search.hour,
          labelOf: (h) => '$h:00',
          onSelected: (h) => cubit.set(hour: h),
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop<void>(),
            child: const Text('Show tables'),
          ),
        ),
      ],
    );
  }
}
