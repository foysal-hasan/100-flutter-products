import 'package:mindbranch/core/core.dart';

Future<String?> promptText(
  BuildContext context, {
  required String title,
  String initial = '',
  String action = 'Save',
}) => context.sheet<String>(
  (_) => _TextPrompt(title: title, initial: initial, action: action),
);

class _TextPrompt extends StatefulWidget {
  const _TextPrompt({
    required this.title,
    required this.initial,
    required this.action,
  });

  final String title;
  final String initial;
  final String action;

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) context.pop(text);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Text(widget.title, style: context.text.titleLarge),
      TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      FilledButton(
        onPressed: _controller.text.trim().isEmpty ? null : _submit,
        child: Text(widget.action),
      ),
    ],
  );
}
