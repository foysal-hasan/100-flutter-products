import 'package:mathsprint/core/core.dart';

import '../../domain/player.dart';
import '../../domain/run.dart';
import '../cubits/prefs_cubit.dart';
import '../train_context.dart';
import '../widgets/style.dart';

/// Creates, edits or deletes a player.
class PlayerFormPage extends StatefulWidget {
  const PlayerFormPage({super.key, this.player});

  final Player? player;

  @override
  State<PlayerFormPage> createState() => _PlayerFormPageState();
}

class _PlayerFormPageState extends State<PlayerFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.player?.name);
  late String _icon = widget.player?.icon ?? playerIcons.first;
  late int _color = widget.player?.color ?? playerColors.first;
  late int _goal = widget.player?.weeklyGoal ?? 5;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final isTaken = context.readAll<Player>().any(
      (p) => p.id != widget.player?.id && p.name.toLowerCase() == name,
    );
    return isTaken ? 'There is already a player with this name' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final players = context.read<CollectionCubit<Player>>();
    final old = widget.player;
    final name = _name.text.trim();
    if (old == null) {
      final player = Player(
        id: newId(),
        name: name,
        icon: _icon,
        color: _color,
        weeklyGoal: _goal,
        createdAt: DateTime.now(),
      );
      players.add(player);
      context.read<PrefsCubit>().change(playerId: player.id);
    } else {
      players.update(
        old.copyWith(name: name, icon: _icon, color: _color, weeklyGoal: _goal),
      );
    }
    context.pop<void>();
  }

  Future<void> _delete(Player player) async {
    final runs = context.read<CollectionCubit<Run>>();
    final owned = runs.items.where((r) => r.playerId == player.id).toList();
    final sure = await context.confirm(
      title: 'Delete ${player.name}?',
      message: '${owned.length} runs and all levels are deleted too.',
      action: 'Delete',
    );
    if (!sure || !mounted) return;
    final players = context.read<CollectionCubit<Player>>();
    context.pop<void>();
    if (!await players.remove(player.id)) return;
    for (final run in owned) {
      await runs.remove(run.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final canDelete = player != null && context.watchAll<Player>().length > 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(player == null ? 'New player' : 'Edit player'),
        actions: [
          if (canDelete)
            IconButton(
              tooltip: 'Delete player',
              onPressed: () => _delete(player),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: PlayerAvatar(icon: _icon, color: _color, size: 112),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              maxLength: 14,
              textCapitalization: TextCapitalization.words,
              validator: _validateName,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SectionHeader(
              'Sign',
              padding: EdgeInsets.only(top: 8, bottom: 10),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final icon in playerIcons)
                  _Swatch(
                    tooltip: icon,
                    isSelected: icon == _icon,
                    color: icon == _icon
                        ? Color(_color)
                        : context.colors.outlineVariant,
                    onTap: () => setState(() => _icon = icon),
                    child: Icon(
                      playerIcon(icon),
                      color: icon == _icon
                          ? Colors.white
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SectionHeader('Colour'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (i, color) in playerColors.indexed)
                  _Swatch(
                    tooltip: 'Colour ${i + 1}',
                    isSelected: color == _color,
                    color: Color(color),
                    onTap: () => setState(() => _color = color),
                    child: color == _color
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
            const SectionHeader('Weekly goal'),
            ChoiceChips<int>(
              values: const [3, 5, 10, 15, 20],
              selected: _goal,
              labelOf: (n) => '$n runs',
              onSelected: (n) => setState(() => _goal = n),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: _save,
          child: Text(player == null ? 'Create player' : 'Save changes'),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.tooltip,
    required this.isSelected,
    required this.color,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(dimension: 50, child: Center(child: child)),
        ),
      ),
    ),
  );
}
