import 'package:velour/core/core.dart';

import '../../domain/look.dart';
import '../../domain/wardrobe.dart';
import '../house_desk.dart';
import '../pages/look_page.dart';
import 'look_art.dart';
import 'look_card.dart';

/// Yesterday and the coming week, one look per day.
class WeekPlan extends StatelessWidget {
  const WeekPlan({super.key});

  Future<void> _choose(BuildContext context, DateTime day) async {
    final plans = context.read<CollectionCubit<PlannedLook>>();
    final look = await context.sheet<Look>((_) => _LookPicker(day));
    if (look == null) return;
    final plan = PlannedLook(id: PlannedLook.idFor(day), lookId: look.id);
    plans.byId(plan.id) == null
        ? await plans.add(plan)
        : await plans.update(plan);
  }

  Future<void> _wear(
    BuildContext context,
    PlannedLook plan,
    Look look,
    List<WardrobeItem> wardrobe,
  ) async {
    final desk = HouseDesk.of(context);
    final wears = await desk.wear(plan, look, wardrobe);
    if (!context.mounted) return;
    showUndo(
      context,
      wears.isEmpty
          ? 'Marked as worn'
          : '${wears.length} pieces got a wear closer to paying off',
      () => desk.undoWear(plan, wears),
    );
  }

  Future<void> _clear(BuildContext context, PlannedLook plan) async {
    final plans = context.read<CollectionCubit<PlannedLook>>();
    if (!await plans.remove(plan.id) || !context.mounted) return;
    showUndo(context, 'Day cleared', () => plans.add(plan));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final plans = context.watch<CollectionCubit<PlannedLook>>();
    final looks = context.watch<CollectionCubit<Look>>();
    final wardrobe = watchWardrobe(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        for (var offset = -1; offset < 7; offset++)
          () {
            final day = DateTime(now.year, now.month, now.day + offset);
            final plan = plans.byId(PlannedLook.idFor(day));
            final look = plan == null ? null : looks.byId(plan.lookId);
            return _DayRow(
              day: day,
              offset: offset,
              look: look,
              isWorn: plan?.isWorn ?? false,
              missing: look == null ? 0 : piecesToBuy(look, wardrobe).length,
              onChoose: () => _choose(context, day),
              onClear: plan == null ? null : () => _clear(context, plan),
              onWorn: plan == null || look == null || offset > 0
                  ? null
                  : () => _wear(context, plan, look, wardrobe),
            );
          }(),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.offset,
    required this.look,
    required this.isWorn,
    required this.missing,
    required this.onChoose,
    required this.onClear,
    required this.onWorn,
  });

  final DateTime day;

  /// Days from today.
  final int offset;
  final Look? look;
  final bool isWorn;

  /// Pieces of the look the client does not own.
  final int missing;
  final VoidCallback onChoose;
  final VoidCallback? onClear;
  final VoidCallback? onWorn;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            SizedBox(
              width: 46,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${day.day}',
                    style: context.text.headlineSmall?.copyWith(
                      color: offset == 0 ? context.colors.tertiary : null,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    offset == 0 ? 'Today' : Fmt.pattern('EEE', day),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            if (look == null)
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: offset < 0
                      ? Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text('Nothing noted', style: muted),
                        )
                      : TextButton.icon(
                          onPressed: onChoose,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Choose a look'),
                        ),
                ),
              )
            else ...[
              GestureDetector(
                onTap: () => context.push<void>(LookPage(lookId: look!.id)),
                child: SizedBox(
                  width: 92,
                  height: 108,
                  child: LookArt(look!.pieces),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(look!.name, style: context.text.titleSmall),
                    Text(
                      isWorn
                          ? 'Worn'
                          : missing == 0
                          ? 'You own every piece'
                          : '$missing ${missing == 1 ? 'piece' : 'pieces'} to '
                                'find',
                      style: muted,
                    ),
                    if (!isWorn)
                      Wrap(
                        spacing: 14,
                        children: [
                          if (onWorn != null)
                            _Link('I wore this', onWorn!)
                          else
                            _Link('Change', onChoose),
                          _Link('Clear', onClear!),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        label,
        style: context.text.labelLarge?.copyWith(
          decoration: TextDecoration.underline,
        ),
      ),
    ),
  );
}

class _LookPicker extends StatelessWidget {
  const _LookPicker(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final looks = context.watch<CollectionCubit<Look>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'What will you wear ${Fmt.pattern('EEEE', day)}?',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        if (looks.isEmpty)
          const Text('Build a look first, then plan it here.')
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 230,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: looks.length,
            itemBuilder: (context, index) =>
                LookCard(looks[index], onTap: () => context.pop(looks[index])),
          ),
      ],
    );
  }
}
