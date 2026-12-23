import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/poll.dart';
import '../cubits/settings_cubit.dart';
import '../poll_scope.dart';
import '../widgets/answer_fields.dart';
import '../widgets/type_picker.dart';
import 'poll_page.dart';

/// Creates a poll, starts from a [template], or edits one without votes.
class ComposePollPage extends StatefulWidget {
  const ComposePollPage({super.key, this.editing, this.template});

  final Poll? editing;
  final Poll? template;

  @override
  State<ComposePollPage> createState() => _ComposePollPageState();
}

class _ComposePollPageState extends State<ComposePollPage> {
  late final Poll? _source = widget.editing ?? widget.template;
  late final _question = TextEditingController(text: _source?.question);
  late final List<TextEditingController> _options = [
    for (final o in _source?.options ?? const <PollOption>[])
      TextEditingController(text: o.label),
    if (_source == null) ...[TextEditingController(), TextEditingController()],
  ];
  late PollCategory _category = _source?.category ?? PollCategory.life;
  late PollType _type = _source?.type ?? PollType.single;
  late Reveal _reveal = _source?.reveal ?? Reveal.afterVote;
  late int _maxPicks = (_source?.maxPicks ?? 2).clamp(2, maxOptions);
  late int _days = context.read<SettingsCubit>().state.runDays;
  String? _questionError;
  String? _optionsError;

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  int get _filled => _options.where((c) => c.text.trim().isNotEmpty).length;

  void _publish() {
    final labels = [
      for (final c in _options)
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ];
    setState(() {
      _questionError = _question.text.trim().length < 5
          ? 'Use at least 5 characters'
          : null;
      _optionsError = optionsProblem(labels);
    });
    if (_questionError != null || _optionsError != null) return;
    final cubit = context.read<CollectionCubit<Poll>>();
    final options = [for (final l in labels) PollOption(l)];
    final maxPicks = _type == PollType.multiple
        ? _maxPicks.clamp(1, options.length)
        : 1;
    if (widget.editing case final current?) {
      cubit.update(
        current.copyWith(
          question: _question.text.trim(),
          options: options,
          category: _category,
          type: _type,
          reveal: _reveal,
          maxPicks: maxPicks,
          myPicks: const [],
          votedAt: () => null,
        ),
      );
      context
        ..pop<void>()
        ..toast('Poll updated');
      return;
    }
    final now = DateTime.now();
    final poll = Poll(
      id: newId(),
      category: _category,
      question: _question.text.trim(),
      options: options,
      authorId: context.meId,
      createdAt: now,
      endsAt: now.add(Duration(days: _days)),
      type: _type,
      reveal: _reveal,
      maxPicks: maxPicks,
    );
    cubit.add(poll);
    context.toast('Your poll is live');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => PollPage(pollId: poll.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit poll' : 'New poll')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          TextField(
            controller: _question,
            maxLength: 120,
            minLines: 1,
            maxLines: 3,
            style: context.text.titleLarge,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'What do you want to know?',
              errorText: _questionError,
            ),
          ),
          const SizedBox(height: Gap.sm),
          TypePicker(
            selected: _type,
            onSelected: (t) => setState(() => _type = t),
          ),
          const SectionHeader('Answers'),
          AnswerFields(
            controllers: _options,
            error: _optionsError,
            onChanged: () => setState(() => _optionsError = null),
          ),
          if (_type == PollType.multiple)
            Row(
              children: [
                const Expanded(child: Text('Voters can pick up to')),
                QuantityStepper(
                  value: _maxPicks,
                  min: 2,
                  max: _filled < 2 ? 2 : _filled,
                  onChanged: (v) => setState(() => _maxPicks = v),
                ),
              ],
            ),
          const SectionHeader('Category'),
          ChoiceChips<PollCategory>(
            values: PollCategory.values,
            selected: _category,
            labelOf: (c) => c.label,
            onSelected: (c) => setState(() => _category = c),
          ),
          const SectionHeader('Voters see results'),
          SegmentedButton<Reveal>(
            showSelectedIcon: false,
            segments: [
              for (final r in Reveal.values)
                ButtonSegment(value: r, label: Text(r.label)),
            ],
            selected: {_reveal},
            onSelectionChanged: (s) => setState(() => _reveal = s.first),
          ),
          if (!isEditing) ...[
            const SectionHeader('Runs for'),
            ChoiceChips<int>(
              values: const [1, 3, 7, 14],
              selected: _days,
              labelOf: (d) => d == 1 ? '1 day' : '$d days',
              onSelected: (d) => setState(() => _days = d),
            ),
          ],
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: _publish,
            child: Text(isEditing ? 'Save changes' : 'Publish poll'),
          ),
        ],
      ),
    );
  }
}
