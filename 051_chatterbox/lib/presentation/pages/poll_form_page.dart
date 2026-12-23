import 'package:chatterbox/core/core.dart';

import '../../domain/poll.dart';
import '../cubits/messenger_cubit.dart';

class PollFormPage extends StatefulWidget {
  const PollFormPage({super.key, required this.chatId});

  final String chatId;

  @override
  State<PollFormPage> createState() => _PollFormPageState();
}

class _PollFormPageState extends State<PollFormPage> {
  final _question = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];
  bool _multiple = false;
  String? _error;

  @override
  void dispose() {
    _question.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  void _post() {
    final labels = [for (final o in _options) o.text.trim()];
    final error = validatePoll(_question.text, labels);
    setState(() => _error = error);
    if (error != null) return;
    context.read<MessengerCubit>().send(
      widget.chatId,
      poll: Poll(
        question: _question.text.trim(),
        allowsMultiple: _multiple,
        options: [
          for (final label in labels)
            if (label.isNotEmpty) PollOption(label),
        ],
      ),
    );
    context.pop();
  }

  void _removeAt(int index) {
    final removed = _options[index];
    setState(() => _options.removeAt(index));
    // The field still holds the controller until this frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New poll')),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _post, child: const Text('Send poll')),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: _question,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Question'),
        ),
        const SectionHeader(
          'Options',
          padding: EdgeInsets.only(top: 12, bottom: 12),
        ),
        for (final (i, option) in _options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              key: ObjectKey(option),
              controller: option,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                counterText: '',
                labelText: 'Option ${i + 1}',
                suffixIcon: _options.length > 2
                    ? IconButton(
                        tooltip: 'Remove option',
                        onPressed: () => _removeAt(i),
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
        if (_options.length < Poll.maxOptions)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _options.add(TextEditingController())),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add option'),
            ),
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Allow several answers'),
          value: _multiple,
          onChanged: (on) => setState(() => _multiple = on),
        ),
        if (_error != null)
          Text(_error!, style: TextStyle(color: context.colors.error)),
      ],
    ),
  );
}
