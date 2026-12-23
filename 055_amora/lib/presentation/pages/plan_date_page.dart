import 'package:amora/core/core.dart';

import '../../domain/date_plan.dart';
import '../cubits/dates_cubit.dart';
import '../cubits/people_cubit.dart';
import '../widgets/portrait_view.dart';

/// Public, easy-to-leave ideas for a first meeting.
const _ideas = [
  ('Coffee and a walk', 'Kettle & Crumb, Harbour Row'),
  ('Late museum opening', 'City Museum, north entrance'),
  ('Food market lunch', 'Old Market Arch'),
  ('Record shop, one pick each', 'Side B, Quay Street'),
  ('Bookshop and tea', 'Larkspur Books, Assembly Square'),
];

class PlanDatePage extends StatefulWidget {
  const PlanDatePage({super.key, required this.personId});

  final String personId;

  @override
  State<PlanDatePage> createState() => _PlanDatePageState();
}

class _PlanDatePageState extends State<PlanDatePage> {
  final _idea = TextEditingController();
  final _place = TextEditingController();
  late DateTime _at;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _at = DateTime(now.year, now.month, now.day + 3, 18, 30);
  }

  @override
  void dispose() {
    _idea.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: now.dateOnly,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (time == null) return;
    setState(
      () =>
          _at = DateTime(day.year, day.month, day.day, time.hour, time.minute),
    );
  }

  void _propose() {
    final dates = context.read<DatesCubit>();
    final error = validateDate(
      idea: _idea.text,
      place: _place.text,
      at: _at,
      now: DateTime.now(),
      plans: dates.items,
    );
    setState(() => _error = error);
    if (error != null) return;
    dates.propose(
      DatePlan(
        id: newId(),
        profileId: widget.personId,
        idea: _idea.text.trim(),
        place: _place.text.trim(),
        at: _at,
        isMine: true,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final person = context.select((PeopleCubit c) => c.byId(widget.personId));
    if (person == null) return Scaffold(appBar: AppBar());
    return Scaffold(
      appBar: AppBar(title: const Text('Plan a date')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _propose,
            child: Text('Ask ${person.firstName}'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            spacing: 14,
            children: [
              PortraitAvatar(person.portrait, size: 56),
              Expanded(
                child: Text(
                  'Somewhere public works best the first time.',
                  style: context.text.bodyLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (idea, place) in _ideas)
                ActionChip(
                  label: Text(idea),
                  onPressed: () => setState(() {
                    _idea.text = idea;
                    _place.text = place;
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _idea,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'What'),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _place,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Where'),
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: _pick,
            child: Row(
              spacing: 14,
              children: [
                Icon(Icons.schedule_rounded, color: context.colors.primary),
                Expanded(
                  child: Text(
                    Fmt.pattern('EEE d MMM, HH:mm', _at),
                    style: context.text.titleMedium,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: context.colors.error),
              ),
            ),
        ],
      ),
    );
  }
}
