import 'package:flutter/services.dart';
import 'package:plantora/core/core.dart';

import '../../domain/care_schedule.dart';
import '../../domain/garden.dart';
import '../garden_desk.dart';
import '../widgets/plant_art.dart';

/// Which plants need water while the owner is away, with a sheet to share.
class HolidayPage extends StatefulWidget {
  const HolidayPage({super.key});

  @override
  State<HolidayPage> createState() => _HolidayPageState();
}

class _HolidayPageState extends State<HolidayPage> {
  late DateTimeRange _dates = () {
    final now = DateTime.now();
    return DateTimeRange(
      start: DateTime(now.year, now.month, now.day + 2),
      end: DateTime(now.year, now.month, now.day + 12),
    );
  }();

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.dateOnly,
      lastDate: DateTime(now.year + 1, now.month, now.day),
      initialDateRange: _dates,
      helpText: 'When are you away?',
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  Future<void> _copy(CareSchedule schedule, List<GardenPlant> plants) async {
    await Clipboard.setData(
      ClipboardData(
        text: sitterSheet(
          schedule: schedule,
          plants: plants,
          from: _dates.start,
          until: _dates.end,
        ),
      ),
    );
    if (mounted) context.toast('Instructions copied, paste them to a friend');
  }

  @override
  Widget build(BuildContext context) {
    final schedule = watchSchedule(context);
    final plants = context.watch<CollectionCubit<GardenPlant>>().items;
    final needs = {
      for (final plant in plants)
        plant: schedule.wateringsBetween(plant, _dates.start, _dates.end),
    };
    final helped = plants.where((p) => needs[p]!.isNotEmpty).toList()
      ..sort((a, b) => needs[b]!.length.compareTo(needs[a]!.length));
    final fine = plants.where((p) => needs[p]!.isEmpty).toList();
    final nights = daysBetween(_dates.start, _dates.end);
    return Scaffold(
      appBar: AppBar(title: const Text('Going away')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            onTap: _pick,
            child: Row(
              spacing: Gap.md,
              children: [
                Icon(Icons.date_range_rounded, color: context.colors.primary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Fmt.weekday(_dates.start)} to '
                        '${Fmt.weekday(_dates.end)}',
                        style: context.text.titleMedium,
                      ),
                      Text('$nights nights', style: context.text.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.edit_calendar_outlined),
              ],
            ),
          ),
          if (helped.isNotEmpty)
            SectionHeader('Need a friend, ${helped.length}'),
          for (final plant in helped)
            _PlantRow(
              plant,
              detail: 'Water ${needs[plant]!.map(Fmt.dayMonth).join(', ')}',
            ),
          if (fine.isNotEmpty) SectionHeader('Fine alone, ${fine.length}'),
          for (final plant in fine)
            _PlantRow(plant, detail: 'Water it the day before you leave'),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: helped.isEmpty ? null : () => _copy(schedule, helped),
          child: Text(
            helped.isEmpty ? 'No help needed' : 'Copy instructions to share',
          ),
        ),
      ),
    );
  }
}

class _PlantRow extends StatelessWidget {
  const _PlantRow(this.plant, {required this.detail});

  final GardenPlant plant;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final species = watchSchedule(context).speciesOf(plant);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: Row(
        spacing: Gap.md,
        children: [
          SizedBox(
            width: 40,
            height: 52,
            child: species == null ? null : PlantArt(species),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plant.nickname, style: context.text.titleMedium),
                Text(
                  detail,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
