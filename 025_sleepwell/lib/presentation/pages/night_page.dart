import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/night_report.dart';
import 'dream_form_page.dart';
import 'night_form_page.dart';

class NightPage extends StatelessWidget {
  const NightPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, Night night) {
    final cubit = context.read<CollectionCubit<Night>>()..remove(id);
    context
      ..pop<void>()
      ..undoToast('Night deleted', () => cubit.add(night));
  }

  @override
  Widget build(BuildContext context) {
    final night = context.watch<CollectionCubit<Night>>().byId(id);
    if (night == null) return Scaffold(appBar: AppBar());
    final dreams = [
      for (final d in context.watch<CollectionCubit<Dream>>().items)
        if (d.date.isSameDay(night.wakeTime)) d,
    ];
    final naps = [
      for (final n in context.watchNaps())
        if (n.start.isSameDay(night.wakeTime)) n,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.weekday(night.wakeTime)),
        actions: [
          IconButton(
            tooltip: 'Edit night',
            onPressed: () => context.push<void>(NightFormPage(night: night)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete night',
            onPressed: () => _delete(context, night),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          NightHero(night),
          const SizedBox(height: Gap.md),
          NightDetails(night),
          if (naps.isNotEmpty) ...[
            const SectionHeader('Naps that day'),
            for (final nap in naps)
              Text(
                '${Fmt.time(nap.start)}, ${nap.minutes} min',
                style: context.text.bodyLarge,
              ),
          ],
          SectionHeader(
            'Dreams',
            actionLabel: 'Add',
            onAction: () =>
                context.push<void>(DreamFormPage(date: night.wakeTime)),
          ),
          if (dreams.isEmpty)
            Text(
              'Nothing written down for this night.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final dream in dreams)
            AppCard(
              onTap: () => context.push<void>(
                DreamFormPage(date: dream.date, dream: dream),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dream.title, style: context.text.titleMedium),
                  const SizedBox(height: Gap.xs),
                  Text(
                    dream.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
