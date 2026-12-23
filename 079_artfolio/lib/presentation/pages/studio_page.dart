import 'dart:math' as math;

import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/studio_cubit.dart';
import '../widgets/art_canvas.dart';
import 'code_sheet.dart';
import 'palettes_page.dart';
import 'publish_page.dart';
import 'variations_page.dart';

/// Generative canvas with live controls and undo. Used as a tab and as a page.
class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<StudioCubit>();
    final state = cubit.state;
    final recipe = state.recipe;
    return Scaffold(
      appBar: AppBar(
        title: Text(state.editing == null ? 'Studio' : 'Editing'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: state.canUndo ? cubit.undo : null,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: state.canRedo ? cubit.redo : null,
            icon: const Icon(Icons.redo_rounded),
          ),
          TextButton(
            onPressed: () => context.push<void>(const PublishPage()),
            child: const Text('Next'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _Context(state: state),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox.expand(child: ArtCanvas(recipe)),
              ),
            ),
            _Tools(recipe: recipe),
            ChoiceChips<ArtStyle>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: ArtStyle.values,
              selected: recipe.style,
              labelOf: (s) => s.label,
              onSelected: (s) => cubit.apply(recipe.copyWith(style: s)),
            ),
            if (recipe.inks.isEmpty)
              _Control(
                label: 'Hue',
                value: recipe.hue / 360,
                display: '${recipe.hue.round() % 360}',
                recipeFor: (v) => recipe.copyWith(hue: v * 359),
              ),
            _Control(
              label: 'Density',
              value: recipe.density,
              display: '${(recipe.density * 100).round()}',
              recipeFor: (v) => recipe.copyWith(density: v),
            ),
            if (recipe.inks.isEmpty)
              _Control(
                label: 'Contrast',
                value: recipe.contrast,
                display: '${(recipe.contrast * 100).round()}',
                recipeFor: (v) => recipe.copyWith(contrast: v),
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

/// Reminds the user what the canvas is linked to and whether it fits a brief.
class _Context extends StatelessWidget {
  const _Context({required this.state});

  final StudioState state;

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final challenge = gallery.challenge(state.challengeId);
    final parent = gallery.artwork(state.parentId);
    final problem = challenge?.problem(state.recipe);
    final text = challenge != null
        ? '${challenge.title}: ${problem ?? 'meets the brief'}'
        : state.editing != null
        ? 'Changing ${state.editing!.title}'
        : parent != null
        ? 'Remixing ${parent.title}'
        : null;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
      child: Row(
        children: [
          Icon(
            problem == null
                ? Icons.check_circle_outline_rounded
                : Icons.info_outline_rounded,
            size: 18,
            color: problem == null ? null : context.colors.tertiary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
          TextButton(
            onPressed: context.read<StudioCubit>().detach,
            child: const Text('Detach'),
          ),
        ],
      ),
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools({required this.recipe});

  final ArtRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StudioCubit>();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Tool(
            icon: Icons.casino_outlined,
            label: 'New seed',
            onTap: () => cubit.apply(
              recipe.copyWith(seed: math.Random().nextInt(ArtRecipe.maxSeed)),
            ),
          ),
          _Tool(
            icon: Icons.grid_view_rounded,
            label: 'Variations',
            onTap: () => context.push<void>(const VariationsPage()),
          ),
          _Tool(
            icon: Icons.palette_outlined,
            label: recipe.inks.isEmpty ? 'Palettes' : 'Fixed inks',
            onTap: () => context.push<void>(const PalettesPage()),
          ),
          _Tool(
            icon: Icons.code_rounded,
            label: 'Code',
            onTap: () => context.sheet<void>((_) => const CodeSheet()),
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        children: [
          Icon(icon, size: 22),
          const SizedBox(height: 2),
          Text(label, style: context.text.labelMedium),
        ],
      ),
    ),
  );
}

/// Slider that previews while dragging and records one undo step at the end.
class _Control extends StatelessWidget {
  const _Control({
    required this.label,
    required this.value,
    required this.display,
    required this.recipeFor,
  });

  final String label;
  final double value;
  final String display;
  final ArtRecipe Function(double value) recipeFor;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StudioCubit>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            SizedBox(
              width: 66,
              child: Text(label, style: context.text.labelLarge),
            ),
            Expanded(
              child: Slider(
                value: value.clamp(0.0, 1.0),
                onChanged: (v) => cubit.preview(recipeFor(v)),
                onChangeEnd: (v) => cubit.apply(recipeFor(v)),
              ),
            ),
            SizedBox(
              width: 30,
              child: Text(
                display,
                textAlign: TextAlign.end,
                style: context.text.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
