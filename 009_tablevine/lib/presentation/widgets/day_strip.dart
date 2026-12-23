import 'package:tablevine/core/core.dart';

class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelected,
    this.isEnabled,
  });

  final List<DateTime> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  /// Dims days without service; they can still be opened.
  final bool Function(DateTime day)? isEnabled;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 86,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: days.length,
      separatorBuilder: (_, _) => const SizedBox(width: Gap.sm),
      itemBuilder: (context, i) {
        final day = days[i];
        final active = day == selected;
        final enabled = isEnabled?.call(day) ?? true;
        final ink = active
            ? context.colors.onPrimary
            : context.colors.onSurface;
        return Opacity(
          opacity: enabled ? 1 : 0.4,
          child: SizedBox(
            width: 60,
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 9),
              color: active ? context.colors.primary : null,
              onTap: () => onSelected(day),
              child: FittedBox(
                child: Column(
                  children: [
                    Text(
                      Fmt.pattern('EEE', day),
                      style: context.text.labelSmall?.copyWith(color: ink),
                    ),
                    Text(
                      '${day.day}',
                      style: context.text.titleLarge?.copyWith(color: ink),
                    ),
                    Text(
                      Fmt.pattern('MMM', day),
                      style: context.text.labelSmall?.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
