import 'dart:async';

import 'package:mindbranch/core/core.dart';

import '../../domain/mind_map.dart';
import '../cubits/prefs_cubit.dart';
import '../map_context.dart';
import 'editor_page.dart';

/// Timed idea collection. Finishing turns the ideas into a map.
class BrainstormPage extends StatefulWidget {
  const BrainstormPage({super.key, this.folderId = ''});

  final String folderId;

  @override
  State<BrainstormPage> createState() => _BrainstormPageState();
}

class _BrainstormPageState extends State<BrainstormPage> {
  final _question = TextEditingController();
  final _idea = TextEditingController();
  final _focus = FocusNode();
  final List<String> _ideas = [];
  int _minutes = 5;
  Timer? _timer;
  int _left = 0;
  bool _started = false;

  @override
  void dispose() {
    _timer?.cancel();
    _question.dispose();
    _idea.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    FocusScope.of(context).unfocus();
    setState(() {
      _started = true;
      _left = _minutes * 60;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left--);
      if (_left <= 0) timer.cancel();
    });
  }

  void _add() {
    final text = _idea.text.trim();
    _idea.clear();
    _focus.requestFocus();
    final known = _ideas.any((i) => i.toLowerCase() == text.toLowerCase());
    if (text.isEmpty) return;
    if (known) return context.toast('You already have that one');
    setState(() => _ideas.insert(0, text));
  }

  void _finish() {
    _timer?.cancel();
    final map = MindMap.withBranches(
      _question.text.trim(),
      _ideas.reversed.toList(),
      layout: context.read<PrefsCubit>().state.layout,
    ).copyWith(folderId: widget.folderId);
    context.mapsCubit.add(map);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => EditorPage(mapId: map.id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Brainstorm')),
    body: _started ? _session(context) : _setup(context),
  );

  Widget _setup(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
    children: [
      Text('What are we solving?', style: context.text.headlineMedium),
      const SizedBox(height: 6),
      Text(
        'Write everything that comes to mind. Sort it out on the map later.',
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 24),
      TextField(
        key: const ValueKey('question'),
        controller: _question,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'How could the studio open on Sundays?',
        ),
      ),
      const SizedBox(height: 12),
      Text('Time', style: context.text.titleMedium),
      const SizedBox(height: 10),
      ChoiceChips<int>(
        values: const [3, 5, 10, 15],
        selected: _minutes,
        labelOf: (m) => '$m min',
        onSelected: (m) => setState(() => _minutes = m),
      ),
      const SizedBox(height: 32),
      FilledButton.icon(
        onPressed: _question.text.trim().isEmpty ? null : _start,
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Start'),
      ),
    ],
  );

  Widget _session(BuildContext context) {
    final over = _left <= 0;
    final urgent = _left <= 30;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Row(
            children: [
              ProgressRing(
                value: _left / (_minutes * 60),
                size: 92,
                thickness: 9,
                color: urgent ? context.colors.tertiary : null,
                child: Text(
                  over ? 'Time' : Fmt.clock(Duration(seconds: _left)),
                  style: context.text.titleMedium,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _question.text.trim(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge,
                    ),
                    Text(
                      countLabel(_ideas.length, 'idea'),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            key: const ValueKey('idea'),
            controller: _idea,
            focusNode: _focus,
            maxLength: 40,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: over ? 'One last thought?' : 'Next idea',
              counterText: '',
              suffixIcon: IconButton(
                tooltip: 'Add',
                onPressed: _add,
                icon: const Icon(Icons.keyboard_return_rounded),
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, idea) in _ideas.indexed)
                    InputChip(
                      label: Text(idea),
                      backgroundColor: Color(
                        nodePalette[(_ideas.length - i) % nodePalette.length],
                      ).withValues(alpha: 0.12),
                      onDeleted: () => setState(() => _ideas.removeAt(i)),
                    ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _ideas.isEmpty ? null : _finish,
              child: const Text('Turn into a map'),
            ),
          ),
        ),
      ],
    );
  }
}
