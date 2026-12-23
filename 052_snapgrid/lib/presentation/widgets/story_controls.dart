import 'package:snapgrid/core/core.dart';

class ProgressBars extends StatelessWidget {
  const ProgressBars({
    super.key,
    required this.animation,
    required this.count,
    required this.current,
  });

  final Animation<double> animation;
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: AnimatedBuilder(
      animation: animation,
      builder: (_, _) => Row(
        spacing: 4,
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: LinearProgressIndicator(
                minHeight: 3,
                borderRadius: BorderRadius.circular(9),
                color: Colors.white,
                backgroundColor: Colors.white30,
                value: i < current ? 1 : (i == current ? animation.value : 0),
              ),
            ),
        ],
      ),
    ),
  );
}

class StoryAction extends StatelessWidget {
  const StoryAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(foregroundColor: Colors.white),
    onPressed: onTap,
    icon: Icon(icon, size: 20),
    label: Text(label),
  );
}

class HighlightDialog extends StatefulWidget {
  const HighlightDialog({super.key});

  @override
  State<HighlightDialog> createState() => _HighlightDialogState();
}

class _HighlightDialogState extends State<HighlightDialog> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Keep as highlight'),
    content: TextField(
      controller: _title,
      autofocus: true,
      maxLength: 15,
      decoration: const InputDecoration(
        labelText: 'Title',
        helperText: 'Stays on your profile after 24 hours',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Cancel'),
      ),
      ListenableBuilder(
        listenable: _title,
        builder: (context, _) => TextButton(
          onPressed: _title.text.trim().isEmpty
              ? null
              : () => context.pop(_title.text),
          child: const Text('Keep'),
        ),
      ),
    ],
  );
}
