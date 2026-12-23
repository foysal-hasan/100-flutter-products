import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/visit_card.dart';
import 'walk_in_page.dart';

/// Front desk view of one guest.
class ClientPage extends StatelessWidget {
  const ClientPage({super.key, required this.id});

  final String id;

  Future<void> _editNote(BuildContext context, Client client) async {
    final note = await context.sheet<String>((_) => _NoteForm(client.note));
    if (note != null && context.mounted) {
      await context.read<CollectionCubit<Client>>().update(
        client.copyWith(note: note),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final client = salon.client(id);
    if (client == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Guest not found',
        ),
      );
    }
    final visits = salon.visits.where((v) => v.clientId == id).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final spent = spentLastYear(visits, DateTime.now());
    final missed = visits.where((v) => v.status == VisitStatus.noShow).length;
    return Scaffold(
      appBar: AppBar(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'client_visit',
        onPressed: () => context.push<void>(
          WalkInPage(day: DateTime.now().dateOnly, clientId: id),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Visit'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              Avatar(client.name, size: 68),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(client.name, style: context.text.headlineSmall),
                    Text('${client.phone} · ${tierFor(spent).label}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(label: 'Visits', value: '${visits.length}'),
              ),
              Expanded(
                child: StatTile(label: '12 months', value: money(spent)),
              ),
              Expanded(
                child: StatTile(label: 'No-shows', value: '$missed'),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            onTap: () => _editNote(context, client),
            child: Row(
              spacing: Gap.md,
              children: [
                const Icon(Icons.medical_information_outlined),
                Expanded(
                  child: Text(
                    client.note.isEmpty
                        ? 'Add allergies or preferences'
                        : client.note,
                  ),
                ),
                const Icon(Icons.edit_outlined, size: 19),
              ],
            ),
          ),
          const SectionHeader('Visits'),
          for (final v in visits)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: VisitCard(v),
            ),
        ],
      ),
    );
  }
}

class _NoteForm extends StatefulWidget {
  const _NoteForm(this.initial);

  final String initial;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Gap.lg,
    children: [
      Text('Allergies and preferences', style: context.text.titleLarge),
      TextField(controller: _text, minLines: 2, maxLines: 5, autofocus: true),
      FilledButton(
        onPressed: () => context.pop(_text.text.trim()),
        child: const Text('Save note'),
      ),
    ],
  );
}
