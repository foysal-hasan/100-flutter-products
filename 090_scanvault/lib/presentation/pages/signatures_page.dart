import 'package:scanvault/core/core.dart';

import '../../domain/geometry.dart';
import '../../domain/signature.dart';
import '../widgets/common.dart';
import '../widgets/signature_view.dart';

/// Saved signatures.
class SignaturesPage extends StatelessWidget {
  const SignaturesPage({super.key});

  void _create(BuildContext context) =>
      context.push<void>(const NewSignaturePage());

  void _remove(BuildContext context, Signature signature) {
    final cubit = context.read<CollectionCubit<Signature>>()
      ..remove(signature.id);
    context.undoable('${signature.name} deleted', () => cubit.add(signature));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Signatures'),
      actions: [
        IconButton(
          tooltip: 'New signature',
          onPressed: () => _create(context),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Signature>(
      empty: EmptyState(
        icon: Icons.draw_outlined,
        title: 'No signature yet',
        message: 'Draw it once, then place it on any page.',
        actionLabel: 'Draw signature',
        onAction: () => _create(context),
      ),
      builder: (context, items) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => AppCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SignatureView(
                  strokes: items[i].strokes,
                  color: Color(items[i].colorValue),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(items[i].name, style: context.text.titleMedium),
                  ),
                  IconButton(
                    tooltip: 'Delete signature',
                    onPressed: () => _remove(context, items[i]),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Drawing pad. Pops with the saved signature.
class NewSignaturePage extends StatefulWidget {
  const NewSignaturePage({super.key});

  @override
  State<NewSignaturePage> createState() => _NewSignaturePageState();
}

class _NewSignaturePageState extends State<NewSignaturePage> {
  static const _inks = [0xFF1D3FA8, 0xFF1B1F24, 0xFF9F1239];

  final _name = TextEditingController(text: 'My signature');
  List<List<Point>> _strokes = const [];
  int _ink = _inks.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _isReady =>
      _strokes.fold<int>(0, (sum, stroke) => sum + stroke.length) > 5;

  void _save() {
    final signature = Signature(
      id: newId(),
      name: _name.text.trim().isEmpty ? 'My signature' : _name.text.trim(),
      strokes: fitStrokes(_strokes),
      colorValue: _ink,
    );
    context.read<CollectionCubit<Signature>>().add(signature);
    context.pop(signature);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('New signature'),
      actions: [
        IconButton(
          tooltip: 'Undo stroke',
          onPressed: _strokes.isEmpty
              ? null
              : () => setState(
                  () => _strokes = _strokes.take(_strokes.length - 1).toList(),
                ),
          icon: const Icon(Icons.undo_rounded),
        ),
      ],
    ),
    // A fixed layout, so drawing never scrolls the page.
    body: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          SignaturePad(
            strokes: _strokes,
            color: Color(_ink),
            onChanged: (strokes) => setState(() => _strokes = strokes),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 14,
            children: [
              Text('Ink', style: context.text.titleSmall),
              for (final ink in _inks)
                Semantics(
                  button: true,
                  selected: ink == _ink,
                  label: 'Ink colour',
                  child: GestureDetector(
                    onTap: () => setState(() => _ink = ink),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: ink == _ink
                          ? context.colors.primary
                          : Colors.transparent,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Color(ink),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: FilledButton(
        onPressed: _isReady ? _save : null,
        child: const Text('Save signature'),
      ),
    ),
  );
}
