import 'package:flutter/services.dart';
import 'package:artfolio/core/core.dart';

import '../../domain/recipe.dart';
import '../cubits/studio_cubit.dart';

/// Shares the current recipe as text, or loads one.
class CodeSheet extends StatefulWidget {
  const CodeSheet({super.key});

  @override
  State<CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<CodeSheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _load() {
    final recipe = ArtRecipe.parse(_code.text);
    if (recipe == null) {
      setState(() => _error = 'This is not a valid recipe code');
      return;
    }
    context.read<StudioCubit>().apply(recipe);
    context.pop<void>();
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) context.toast('Recipe code copied');
  }

  @override
  Widget build(BuildContext context) {
    final code = context.watch<StudioCubit>().state.recipe.code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Recipe code', style: context.text.titleLarge),
        const SizedBox(height: 4),
        const Text('Anyone with this code can redraw the exact same image.'),
        const SizedBox(height: 14),
        AppCard(
          onTap: () => _copy(code),
          child: Row(
            children: [
              Expanded(child: Text(code, style: context.text.titleMedium)),
              const Icon(Icons.copy_rounded, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _code,
          autocorrect: false,
          onSubmitted: (_) => _load(),
          decoration: InputDecoration(
            labelText: 'Paste a code',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _load, child: const Text('Load on canvas')),
      ],
    );
  }
}
