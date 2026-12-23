import 'package:taskflow/core/core.dart';

/// Text field with a submit button that clears itself after use.
class InlineInput extends StatefulWidget {
  const InlineInput({
    super.key,
    required this.hint,
    required this.tooltip,
    required this.onSubmit,
    this.icon = Icons.add_rounded,
  });

  final String hint;
  final String tooltip;
  final IconData icon;
  final ValueChanged<String> onSubmit;

  @override
  State<InlineInput> createState() => _InlineInputState();
}

class _InlineInputState extends State<InlineInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    textCapitalization: TextCapitalization.sentences,
    onSubmitted: (_) => _submit(),
    decoration: InputDecoration(
      hintText: widget.hint,
      suffixIcon: IconButton(
        tooltip: widget.tooltip,
        onPressed: _submit,
        icon: Icon(widget.icon),
      ),
    ),
  );
}
