import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../../domain/runtime/runner.dart';
import '../dojo_context.dart';
import '../widgets/code_block.dart';
import '../widgets/code_editor.dart';

/// Free JavaScript editor with a console. Edits [snippet] when given.
class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({super.key, this.snippet, this.code});

  final Snippet? snippet;
  final String? code;

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  static const _welcome =
      "// Runs on your phone, no connection needed.\nconst name = 'world';\nconsole.log(`Hello, \${name}!`);\n";

  late final _code = CodeController(
    text: widget.snippet?.code ?? widget.code ?? _welcome,
  );
  late Snippet? _snippet = widget.snippet;
  late String _saved = _code.text;
  RunOutput? _output;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _run() {
    FocusScope.of(context).unfocus();
    setState(() => _output = runCode(_code.text));
  }

  Future<bool> _save() async {
    var title = _snippet?.title;
    if (title == null) {
      title = await context.sheet<String>((_) => const _TitleSheet());
      if (title == null || !mounted) return false;
    }
    final snippet = Snippet(
      id: _snippet?.id ?? newId(),
      title: title,
      code: _code.text,
      updatedAt: DateTime.now(),
    );
    final cubit = context.read<CollectionCubit<Snippet>>();
    _snippet == null ? cubit.add(snippet) : cubit.update(snippet);
    setState(() {
      _snippet = snippet;
      _saved = _code.text;
    });
    context.toast('Saved as "$title"');
    return true;
  }

  Future<void> _leave() async {
    final keep = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save your changes?'),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: const Text('Discard'),
          ),
          TextButton(
            onPressed: () => context.pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (keep == null || !mounted) return;
    if (keep && !await _save()) return;
    if (!mounted) return;
    setState(() => _saved = _code.text);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _code,
    builder: (context, _) => PopScope(
      canPop: _code.text == _saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_snippet?.title ?? 'Playground'),
          actions: [
            if (_snippet case final s?)
              IconButton(
                tooltip: 'Delete snippet',
                onPressed: () {
                  _saved = _code.text;
                  context
                    ..removeWithUndo(s, 'Snippet deleted')
                    ..pop<void>();
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            IconButton(
              tooltip: 'Save snippet',
              onPressed: _code.text == _saved && _snippet != null
                  ? null
                  : _save,
              icon: const Icon(Icons.save_outlined),
            ),
          ],
        ),
        floatingActionButton: MediaQuery.viewInsetsOf(context).bottom > 0
            ? FloatingActionButton.small(
                tooltip: 'Run',
                onPressed: _run,
                child: const Icon(Icons.play_arrow_rounded),
              )
            : null,
        body: Column(
          children: [
            Expanded(
              flex: 3,
              child: CodeEditor(
                controller: _code,
                errorLine: _output?.error?.line,
              ),
            ),
            Expanded(
              flex: 2,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Output', style: context.text.titleMedium),
                      ),
                      FilledButton.icon(
                        onPressed: _run,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Run'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_output case final output?)
                    ConsoleView(
                      lines: output.console.isEmpty && output.error == null
                          ? const ['Finished without output']
                          : output.console,
                      error: output.error == null
                          ? null
                          : 'Line ${output.error!.line}: ${output.error}',
                    )
                  else
                    Text(
                      'Use console.log to print values.',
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
    ),
  );
}

class _TitleSheet extends StatefulWidget {
  const _TitleSheet();

  @override
  State<_TitleSheet> createState() => _TitleSheetState();
}

class _TitleSheetState extends State<_TitleSheet> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) context.pop(_title.text.trim());
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save snippet', style: context.text.titleLarge),
        const SizedBox(height: 14),
        TextFormField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: 14),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    ),
  );
}
