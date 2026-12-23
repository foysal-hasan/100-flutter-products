import 'package:nutrilog/core/core.dart';

import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../../domain/profile.dart';
import '../cubits/prefs_cubit.dart';
import 'day_page.dart';
import 'weight_page.dart';

class HighlightsPage extends StatefulWidget {
  const HighlightsPage({super.key});

  @override
  State<HighlightsPage> createState() => _HighlightsPageState();
}

class _HighlightsPageState extends State<HighlightsPage> {
  late final DateTime _seen =
      context.read<PrefsCubit>().state.highlightsSeen ??
      addDays(DateTime.now().dateOnly, -3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<PrefsCubit>();
      cubit.save(cubit.state.copyWith(highlightsSeen: DateTime.now()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = highlights(
      context.watchDiary(),
      context.watch<CollectionCubit<WeighIn>>().items,
      DateTime.now(),
      energy: context.energy,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Highlights')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.auto_awesome_outlined,
              title: 'Nothing to report yet',
              message:
                  'Log a few full days and the good and the odd ones '
                  'show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(indent: 56),
              itemBuilder: (context, i) =>
                  _HighlightTile(items[i], isNew: items[i].date.isAfter(_seen)),
            ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile(this.item, {required this.isNew});

  final Highlight item;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (item.kind) {
      HighlightKind.target => (
        Icons.check_circle_rounded,
        context.colors.primary,
      ),
      HighlightKind.streak => (
        Icons.local_fire_department_rounded,
        context.colors.tertiary,
      ),
      HighlightKind.protein => (Icons.egg_alt_rounded, const Color(0xFFE5674C)),
      HighlightKind.fiber => (Icons.grass_rounded, const Color(0xFF4F9A3A)),
      HighlightKind.weight => (
        Icons.monitor_weight_rounded,
        const Color(0xFF4C8DD9),
      ),
      HighlightKind.over => (
        Icons.trending_up_rounded,
        context.colors.tertiary,
      ),
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      onTap: () => context.push<void>(
        item.kind == HighlightKind.weight
            ? const WeightPage()
            : DayPage(day: item.date),
      ),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.15),
        child: Icon(icon, color: tone, size: 22),
      ),
      title: Text(
        item.title,
        style: TextStyle(fontWeight: isNew ? FontWeight.w700 : null),
      ),
      subtitle: Text(item.body),
      trailing: Text(
        item.date.isSameDay(DateTime.now()) ? 'Today' : Fmt.dayMonth(item.date),
        style: context.text.labelMedium,
      ),
    );
  }
}
