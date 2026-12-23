import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/schedule.dart';
import '../widgets/fast_context.dart';
import '../widgets/fields.dart';
import 'fast_page.dart';

/// Ends the running fast, edits a finished one, or adds one by hand.
class FastFormPage extends StatefulWidget {
  const FastFormPage.finish(Fast this.fast, {super.key}) : isFinish = true;

  const FastFormPage.edit(Fast this.fast, {super.key}) : isFinish = false;

  const FastFormPage.add({super.key}) : fast = null, isFinish = false;

  final Fast? fast;
  final bool isFinish;

  @override
  State<FastFormPage> createState() => _FastFormPageState();
}

class _FastFormPageState extends State<FastFormPage> {
  late final _note = TextEditingController(text: widget.fast?.note);
  late DateTime _end;
  late DateTime _start;
  late int _goal = widget.fast?.goalHours ?? FastingPlan.classic.fastHours;
  late Feeling? _feeling = widget.fast?.feeling;

  @override
  void initState() {
    super.initState();
    // Set before the first build, which compares them with the current time.
    _end = widget.fast?.end ?? DateTime.now();
    _start = widget.fast?.start ?? _end.subtract(const Duration(hours: 16));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fast = Fast(
      id: widget.fast?.id ?? newId(),
      goalHours: _goal,
      start: _start,
      end: _end,
      feeling: _feeling,
      note: _note.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Fast>>();
    if (widget.fast != null && !widget.isFinish) {
      context.pop<void>();
      await cubit.update(fast);
      return;
    }
    final saved = widget.fast == null ? cubit.add(fast) : cubit.update(fast);
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => FastPage(fastId: fast.id)),
    );
    await saved;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final problem = fastProblem(
      start: _start,
      end: _end,
      fasts: context.fasts,
      now: now,
      exceptId: widget.fast?.id,
    );
    final length = _end.difference(_start);
    final reached = length.inMinutes >= _goal * 60;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isFinish
              ? 'End fast'
              : widget.fast == null
              ? 'Add a fast'
              : 'Edit fast',
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: widget.isFinish ? 'Finish' : 'Save fast',
        onPressed: problem == null ? _save : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color:
                  (reached ? context.colors.tertiary : context.colors.primary)
                      .withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  problem == null ? formatHours(length) : '--',
                  style: context.text.displayMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  problem ??
                      (reached
                          ? 'You reached your $_goal hour goal'
                          : '${formatHours(Duration(hours: _goal) - length)} short of $_goal hours, and that is fine'),
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: problem == null ? null : context.colors.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          DateTimeField(
            label: 'Started',
            value: _start,
            lastDate: now,
            onChanged: (at) => setState(() => _start = at),
          ),
          const SizedBox(height: 14),
          DateTimeField(
            label: 'Ended',
            value: _end,
            lastDate: now,
            onChanged: (at) => setState(() => _end = at),
          ),
          if (!widget.isFinish) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text('Goal in hours', style: context.text.titleMedium),
                ),
                QuantityStepper(
                  value: _goal,
                  min: minPlanHours,
                  max: maxPlanHours,
                  onChanged: (n) => setState(() => _goal = n),
                ),
              ],
            ),
          ],
          const FieldLabel('How did it feel?'),
          FeelingPicker(
            selected: _feeling,
            onSelected: (f) => setState(() => _feeling = f),
          ),
          const FieldLabel('Note'),
          TextField(
            controller: _note,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What made it easier or harder?',
            ),
          ),
        ],
      ),
    );
  }
}
