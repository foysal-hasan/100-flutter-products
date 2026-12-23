import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../../domain/people.dart';
import '../../domain/pet.dart';
import '../../domain/pet_view.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import '../widgets/record_sheet.dart';
import '../widgets/task_sheet.dart';
import '../widgets/task_tile.dart';
import '../widgets/weight_section.dart';
import 'alert_page.dart';
import 'edit_alert_page.dart';
import 'edit_pet_page.dart';
import 'passport_page.dart';

enum CareTab {
  plan('Plan'),
  records('Records'),
  weight('Weight');

  const CareTab(this.label);

  final String label;
}

/// Care plan, history and weight of one family pet.
class CarePage extends StatefulWidget {
  const CarePage({super.key, required this.petId});

  final String petId;

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  CareTab _tab = CareTab.plan;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final pet = view.pet(widget.petId);
    if (pet == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Pet passport',
            onPressed: () => context.push<void>(PassportPage(petId: pet.id)),
            icon: const Icon(Icons.badge_outlined),
          ),
          IconButton(
            tooltip: 'Edit pet',
            onPressed: () => context.push<void>(EditPetPage(editing: pet)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _Header(pet: pet, alert: view.activeAlertFor(pet.id)),
          const SizedBox(height: Gap.lg),
          SegmentedButton<CareTab>(
            showSelectedIcon: false,
            segments: [
              for (final t in CareTab.values)
                ButtonSegment(value: t, label: Text(t.label)),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
          const SizedBox(height: Gap.lg),
          switch (_tab) {
            CareTab.plan => _PlanTab(pet: pet, view: view),
            CareTab.records => _RecordsTab(pet: pet, view: view),
            CareTab.weight => WeightSection(pet: pet, view: view),
          },
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.pet, required this.alert});

  final Pet pet;
  final PetAlert? alert;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          SizedBox.square(
            dimension: 116,
            child: PetPortrait(pet: pet, radius: 30),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.name, style: context.text.headlineMedium),
                Text('${pet.breed}, ${ageLabel(pet.born, DateTime.now())}'),
                if (pet.since != null)
                  Text(
                    'With you since ${Fmt.pattern('MMMM y', pet.since!)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      if (alert case final active?) ...[
        const SizedBox(height: Gap.lg),
        AppCard(
          color: context.colors.error.withValues(alpha: 0.09),
          onTap: () => context.push<void>(AlertPage(alertId: active.id)),
          child: Row(
            children: [
              Icon(Icons.campaign_rounded, color: context.colors.error),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Text(
                  '${pet.name} is reported missing',
                  style: context.text.titleSmall,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    ],
  );
}

class _PlanTab extends StatelessWidget {
  const _PlanTab({required this.pet, required this.view});

  final Pet pet;
  final PetView view;

  @override
  Widget build(BuildContext context) {
    final tasks = view.tasksOf(pet.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tasks.isEmpty)
          const EmptyState(
            icon: Icons.event_repeat_rounded,
            title: 'Nothing planned',
            message: 'Add medicine, grooming or vet dates.',
          ),
        for (final t in tasks)
          TaskTile(key: ValueKey('${t.id}_${t.due}'), task: t),
        const SizedBox(height: Gap.sm),
        FilledButton.icon(
          onPressed: () => showTaskSheet(context, petId: pet.id),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add reminder'),
        ),
        if (view.activeAlertFor(pet.id) == null)
          TextButton.icon(
            onPressed: () => context.push<void>(EditAlertPage(pet: pet)),
            icon: const Icon(Icons.campaign_outlined),
            label: Text('${pet.name} is missing'),
          ),
      ],
    );
  }
}

class _RecordsTab extends StatelessWidget {
  const _RecordsTab({required this.pet, required this.view});

  final Pet pet;
  final PetView view;

  @override
  Widget build(BuildContext context) {
    final records = view.recordsOf(pet.id);
    int? year;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => showRecordSheet(context, petId: pet.id),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add record'),
        ),
        if (records.isEmpty)
          const EmptyState(
            icon: Icons.folder_open_rounded,
            title: 'No records',
            message: 'Vet visits, treatments and purchases go here.',
          ),
        for (final r in records) ...[
          if (year != (year = r.date.year)) SectionHeader('$year'),
          _RecordRow(r),
        ],
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow(this.record);

  final CareRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final valid = r.validUntil;
    return Dismissible(
      key: ValueKey(r.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: context.colors.error,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(Icons.delete_rounded, color: context.colors.onError),
      ),
      onDismissed: (_) => context.deleteRecord(r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showRecordSheet(context, petId: r.petId, editing: r),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: r.type.color.withValues(alpha: 0.13),
                child: Icon(r.type.icon, size: 20, color: r.type.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title, style: context.text.titleSmall),
                    Text(
                      '${Fmt.dayMonth(r.date)}${valid == null ? '' : ', valid until ${Fmt.date(valid)}'}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (r.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(r.note, style: context.text.bodyMedium),
                      ),
                  ],
                ),
              ),
              if (r.cost > 0)
                Text(Fmt.money(r.cost), style: context.text.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
