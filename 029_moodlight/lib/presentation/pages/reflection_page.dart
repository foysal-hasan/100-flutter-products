import 'package:moodlight/core/core.dart';

import '../../domain/reflection.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';

/// Quiet writing page for one prompt.
class ReflectionPage extends StatefulWidget {
  const ReflectionPage({super.key, required this.prompt, this.reflection});

  final String prompt;
  final Reflection? reflection;

  @override
  State<ReflectionPage> createState() => _ReflectionPageState();
}

class _ReflectionPageState extends State<ReflectionPage> {
  late final _answer = TextEditingController(text: widget.reflection?.answer);
  late String _prompt = widget.prompt;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _another() => setState(
    () => _prompt = prompts[(prompts.indexOf(_prompt) + 1) % prompts.length],
  );

  Future<void> _save() async {
    final old = widget.reflection;
    final reflection = Reflection(
      id: old?.id ?? newId(),
      prompt: _prompt,
      answer: _answer.text.trim(),
      at: old?.at ?? DateTime.now(),
    );
    final cubit = context.read<CollectionCubit<Reflection>>();
    context.pop<void>();
    await (old == null ? cubit.add(reflection) : cubit.update(reflection));
  }

  @override
  Widget build(BuildContext context) {
    final old = widget.reflection;
    return Scaffold(
      appBar: AppBar(
        title: Text(old == null ? '' : Fmt.weekday(old.at)),
        actions: [
          if (old == null)
            TextButton.icon(
              onPressed: _another,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Another question'),
            )
          else
            IconButton(
              tooltip: 'Delete reflection',
              onPressed: () => context
                ..removeWithUndo<Reflection>(old, 'Reflection deleted')
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _answer,
        builder: (_, _) => BottomAction(
          label: 'Keep it',
          onPressed: _answer.text.trim().isEmpty ? null : _save,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        children: [
          Text(_prompt, style: context.text.headlineMedium),
          const SizedBox(height: 20),
          TextField(
            controller: _answer,
            autofocus: old == null,
            minLines: 12,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.titleMedium?.copyWith(
              height: 1.6,
              fontWeight: FontWeight.w400,
            ),
            decoration: const InputDecoration(
              hintText: 'Write for yourself. Spelling does not matter.',
            ),
          ),
        ],
      ),
    );
  }
}
