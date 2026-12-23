import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';
import '../../domain/session.dart';
import '../../domain/sticker.dart';
import '../cubits/settings_cubit.dart';
import '../family_context.dart';
import '../widgets/buddy.dart';

/// Adds a child, or edits and removes one. Reached through the gate.
class PlayerFormPage extends StatefulWidget {
  const PlayerFormPage({super.key, this.player});

  final Player? player;

  @override
  State<PlayerFormPage> createState() => _PlayerFormPageState();
}

class _PlayerFormPageState extends State<PlayerFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.player?.name);
  late Animal _animal = widget.player?.animal ?? Animal.rabbit;
  late int _age = widget.player?.age ?? 4;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = value?.trim().toLowerCase();
    final taken = context.read<CollectionCubit<Player>>().items.any(
      (p) => p.id != widget.player?.id && p.name.toLowerCase() == name,
    );
    return Validators.required(value) ??
        (taken ? 'Another child has this name' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final player = Player(
      id: widget.player?.id ?? newId(),
      name: _name.text.trim(),
      animal: _animal,
      age: _age,
    );
    final cubit = context.read<CollectionCubit<Player>>();
    if (widget.player == null) {
      cubit.add(player);
      context.read<FamilySettingsCubit>().choosePlayer(player.id);
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      cubit.update(player);
      context.pop();
    }
  }

  Future<void> _delete() async {
    final player = widget.player!;
    final ok = await context.confirm(
      title: 'Remove ${player.name}?',
      message: 'All games, stars and stickers are deleted too.',
      action: 'Remove',
    );
    if (!ok || !mounted) return;
    final family = context.readFamily();
    final players = context.read<CollectionCubit<Player>>();
    final sessions = context.read<CollectionCubit<Session>>();
    final stickers = context.read<CollectionCubit<OwnedSticker>>();
    Navigator.of(context).popUntil((r) => r.isFirst);
    for (final s in family.gamesOf(player.id)) {
      await sessions.remove(s.id);
    }
    for (final s in family.stickers.where((s) => s.playerId == player.id)) {
      await stickers.remove(s.id);
    }
    await players.remove(player.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.player == null ? 'Add a child' : 'Edit ${widget.player!.name}',
      ),
      actions: [
        if (widget.player != null)
          IconButton(
            tooltip: 'Remove child',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(child: Buddy(_animal, size: 130, mood: Mood.cheer)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            maxLength: 14,
            validator: _validate,
            decoration: const InputDecoration(labelText: 'Name or nickname'),
          ),
          const SizedBox(height: 8),
          Text('Buddy', style: context.text.titleMedium),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (final a in Animal.values)
                Material(
                  color: a == _animal
                      ? context.colors.primary.withValues(alpha: 0.28)
                      : context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => _animal = a),
                    child: Center(child: Buddy(a, size: 58)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text('Age', style: context.text.titleMedium),
          const SizedBox(height: 10),
          ChoiceChips<int>(
            values: [for (var a = Player.minAge; a <= Player.maxAge; a++) a],
            selected: _age,
            onSelected: (a) => setState(() => _age = a),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _save,
            child: Text(widget.player == null ? 'Start playing' : 'Save'),
          ),
        ],
      ),
    ),
  );
}
