import 'package:artfolio/core/core.dart';

import '../../domain/recipe.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/studio_cubit.dart';
import '../widgets/art_canvas.dart';

/// Palette library. Choosing one fixes the inks of the current canvas.
class PalettesPage extends StatelessWidget {
  const PalettesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final studio = context.watch<StudioCubit>();
    final recipe = studio.state.recipe;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Palettes'),
        actions: [
          IconButton(
            tooltip: 'Keep current colours',
            onPressed: () => context.sheet<void>(
              (_) => PaletteForm(
                inks: [for (final c in recipe.palette) c.toARGB32()],
              ),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: CollectionView<ArtPalette>(
        builder: (context, palettes) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 118, height: 138, child: ArtCanvas(recipe)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.inks.isEmpty
                            ? 'Colours follow the hue and contrast sliders.'
                            : 'Colours are fixed. The sliders shape the '
                                  'drawing only.',
                        style: context.text.bodyLarge,
                      ),
                      if (recipe.inks.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              studio.apply(recipe.copyWith(inks: const [])),
                          child: const Text('Release the palette'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            for (final palette in palettes)
              _PaletteRow(
                palette: palette,
                isActive: recipe.copyWith(inks: palette.inks) == recipe,
                onTap: () => studio.apply(recipe.copyWith(inks: palette.inks)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({
    required this.palette,
    required this.isActive,
    required this.onTap,
  });

  final ArtPalette palette;
  final bool isActive;
  final VoidCallback onTap;

  void _delete(BuildContext context) {
    final palettes = context.read<CollectionCubit<ArtPalette>>()
      ..remove(palette.id);
    context.undoable('Palette deleted', () => palettes.add(palette));
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 58,
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                width: isActive ? 3 : 1,
                color: isActive
                    ? context.colors.tertiary
                    : context.colors.outlineVariant,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final ink in palette.inks)
                  Expanded(child: ColoredBox(color: Color(ink))),
              ],
            ),
          ),
          SizedBox(
            height: 42,
            child: Row(
              children: [
                Expanded(
                  child: Text(palette.name, style: context.text.titleSmall),
                ),
                if (palette.isMine) ...[
                  IconButton(
                    tooltip: 'Edit ${palette.name}',
                    onPressed: () => context.sheet<void>(
                      (_) => PaletteForm(palette: palette, inks: palette.inks),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton(
                    tooltip: 'Delete ${palette.name}',
                    onPressed: () => _delete(context),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Names a palette and tunes each ink by hue, strength and lightness.
class PaletteForm extends StatefulWidget {
  const PaletteForm({super.key, required this.inks, this.palette});

  final ArtPalette? palette;
  final List<int> inks;

  @override
  State<PaletteForm> createState() => _PaletteFormState();
}

class _PaletteFormState extends State<PaletteForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.palette?.name);
  late final List<HSLColor> _inks = [
    for (final ink in widget.inks) HSLColor.fromColor(Color(ink)),
  ];
  int _selected = 1;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set(HSLColor color) => setState(() => _inks[_selected] = color);

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<ArtPalette>>();
    final palette = ArtPalette(
      id: widget.palette?.id ?? newId(),
      name: _name.text.trim(),
      inks: [for (final ink in _inks) ink.toColor().toARGB32()],
      isMine: true,
    );
    widget.palette == null ? cubit.add(palette) : cubit.update(palette);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final ink = _inks[_selected];
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.palette == null ? 'New palette' : 'Edit palette',
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 64,
            child: Row(
              children: [
                for (final (i, color) in _inks.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == _selected,
                      label: i == 0 ? 'Ground' : 'Ink $i',
                      child: GestureDetector(
                        onTap: () => setState(() => _selected = i),
                        child: Container(
                          color: color.toColor(),
                          foregroundDecoration: i == _selected
                              ? BoxDecoration(
                                  border: Border.all(
                                    color: context.colors.tertiary,
                                    width: 4,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final (label, value, change) in [
            ('Hue', ink.hue / 360, (double v) => ink.withHue(v * 359)),
            ('Strength', ink.saturation, ink.withSaturation),
            ('Lightness', ink.lightness, ink.withLightness),
          ])
            Row(
              children: [
                SizedBox(width: 78, child: Text(label)),
                Expanded(
                  child: Slider(
                    value: value.clamp(0.0, 1.0),
                    onChanged: (v) => _set(change(v)),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: const Text('Save palette')),
        ],
      ),
    );
  }
}
