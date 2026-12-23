import 'package:amora/core/core.dart';

import '../widgets/lookups.dart';
import '../widgets/portrait_style.dart';
import '../widgets/portrait_view.dart';

/// Builds the user's illustrated portrait.
class PortraitPage extends StatefulWidget {
  const PortraitPage({super.key});

  @override
  State<PortraitPage> createState() => _PortraitPageState();
}

class _PortraitPageState extends State<PortraitPage> {
  late var _portrait = context.readMe().portrait;

  void _save() {
    context.read<OwnCubit>().update(
      context.readMe().copyWith(portrait: _portrait),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your portrait')),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save')),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Center(
          child: SizedBox(
            width: 236,
            height: 268,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: PortraitView(_portrait, label: 'Your portrait'),
            ),
          ),
        ),
        const SectionHeader('Hair'),
        SizedBox(
          height: 84,
          child: Row(
            spacing: 8,
            children: [
              for (var i = 0; i < PortraitStyle.styleCount; i++)
                Expanded(
                  child: _Tile(
                    isSelected: _portrait.style == i,
                    label: 'Hair style ${i + 1}',
                    onTap: () => setState(
                      () => _portrait = _portrait.copyWith(style: i),
                    ),
                    child: PortraitView(_portrait.copyWith(style: i)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Swatches(
          label: 'Hair colour',
          colors: PortraitStyle.hairs,
          selected: _portrait.hair,
          onSelected: (i) =>
              setState(() => _portrait = _portrait.copyWith(hair: i)),
        ),
        const SectionHeader('Skin'),
        _Swatches(
          label: 'Skin tone',
          colors: PortraitStyle.skins,
          selected: _portrait.skin,
          onSelected: (i) =>
              setState(() => _portrait = _portrait.copyWith(skin: i)),
        ),
        const SectionHeader('Top'),
        _Swatches(
          label: 'Top colour',
          colors: PortraitStyle.tops,
          selected: _portrait.top,
          onSelected: (i) =>
              setState(() => _portrait = _portrait.copyWith(top: i)),
        ),
        const SectionHeader('Backdrop'),
        _Swatches(
          label: 'Backdrop',
          colors: [for (final (_, deep) in PortraitStyle.backdrops) deep],
          selected: _portrait.backdrop,
          onSelected: (i) =>
              setState(() => _portrait = _portrait.copyWith(backdrop: i)),
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.isSelected,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final bool isSelected;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isSelected,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: 3,
            color: isSelected ? context.colors.primary : Colors.transparent,
          ),
        ),
        child: child,
      ),
    ),
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.label,
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<Color> colors;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (i, color) in colors.indexed)
        Semantics(
          button: true,
          selected: i == selected,
          label: '$label ${i + 1}',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onSelected(i),
            child: Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2.5,
                  color: i == selected
                      ? context.colors.primary
                      : Colors.transparent,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
    ],
  );
}
