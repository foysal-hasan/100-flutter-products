import 'package:classmate/core/core.dart';

import '../../domain/course.dart';

/// Edits grade components in steps of five percent.
class WeightsEditor extends StatelessWidget {
  const WeightsEditor({
    super.key,
    required this.weights,
    required this.onChanged,
  });

  final List<GradeWeight> weights;
  final ValueChanged<List<GradeWeight>> onChanged;

  void _set(int index, int percent) => onChanged([
    for (final (i, w) in weights.indexed)
      i == index ? GradeWeight(w.name, percent) : w,
  ]);

  Future<void> _add(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog({for (final w in weights) w.name}),
    );
    if (name == null) return;
    final total = weights.fold(0, (s, w) => s + w.percent);
    onChanged([...weights, GradeWeight(name, (100 - total).clamp(5, 100))]);
  }

  @override
  Widget build(BuildContext context) {
    final total = weights.fold(0, (s, w) => s + w.percent);
    return Card(
      child: Column(
        children: [
          for (final (i, w) in weights.indexed) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      w.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Less ${w.name}',
                    onPressed: w.percent > 5
                        ? () => _set(i, w.percent - 5)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                  ),
                  SizedBox(
                    width: 42,
                    child: Text(
                      '${w.percent}%',
                      textAlign: TextAlign.center,
                      style: context.text.titleSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'More ${w.name}',
                    onPressed: w.percent < 100
                        ? () => _set(i, w.percent + 5)
                        : null,
                    icon: const Icon(Icons.add_rounded, size: 18),
                  ),
                  IconButton(
                    tooltip: 'Remove ${w.name}',
                    onPressed: weights.length > 1
                        ? () => onChanged([...weights]..removeAt(i))
                        : null,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
            const Divider(indent: 16),
          ],
          ListTile(
            leading: Icon(Icons.add_rounded, color: context.colors.primary),
            title: const Text('Add component'),
            trailing: Text(
              'Total $total%',
              style: context.text.titleSmall?.copyWith(
                color: total == 100
                    ? context.colors.primary
                    : context.colors.error,
              ),
            ),
            onTap: () => _add(context),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.taken);

  final Set<String> taken;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty || widget.taken.contains(name)) {
      setState(() => _error = name.isEmpty ? 'Required' : 'Already in use');
      return;
    }
    context.pop(name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Grade component'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: 'For example Quizzes',
        errorText: _error,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _submit, child: const Text('Add')),
    ],
  );
}
