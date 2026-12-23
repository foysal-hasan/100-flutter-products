import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../cubits/turntable_cubit.dart';
import '../widgets/record_sections.dart';
import '../widgets/track_list.dart';
import '../widgets/vinyl.dart';
import 'artist_page.dart';
import 'loan_form_page.dart';
import 'record_form_page.dart';
import 'sell_page.dart';

class RecordPage extends StatelessWidget {
  const RecordPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, VinylRecord record) {
    final records = context.read<CollectionCubit<VinylRecord>>()
      ..remove(record.id);
    context
      ..undoable('${record.title} removed', () => records.add(record))
      ..pop<void>();
  }

  void _play(BuildContext context, VinylRecord record) {
    context.read<TurntableCubit>()
      ..load(record)
      ..toggle();
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.toast('On the turntable: ${record.title}');
  }

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final record = crate.record(id);
    if (record == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.album_outlined,
          title: 'No longer in your crate',
        ),
      );
    }
    final loan = crate.activeLoan(id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit record',
            onPressed: () => context.push<void>(RecordFormPage(record: record)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: loan == null,
                value: () => context.push<void>(SellPage(record: record)),
                child: const Text('Record a sale'),
              ),
              PopupMenuItem(
                value: () => _delete(context, record),
                child: const Text('Remove from crate'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Center(child: Sleeve(record: record, size: 218)),
          const SizedBox(height: 22),
          Text(record.title, style: context.text.headlineMedium),
          InkWell(
            onTap: () => context.push<void>(ArtistPage(name: record.artist)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                record.artist,
                style: context.text.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
          Text(
            '${record.label} ${record.catalogue}, ${record.year}, '
            '${record.format.label}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (loan != null)
            RecordLoanNotice(loan: loan)
          else
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: record.tracks.isEmpty
                        ? null
                        : () => _play(context, record),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push<void>(LoanFormPage(record: record)),
                    child: const Text('Lend'),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 18),
          RecordValueCard(record: record),
          if (record.tracks.isNotEmpty) ...[
            const SectionHeader('Tracks'),
            TrackList(record: record),
          ],
          const SectionHeader('Care and storage'),
          RecordCare(crate: crate, record: record),
          if (record.notes.isNotEmpty) ...[
            const SectionHeader('Notes'),
            Text(record.notes, style: context.text.bodyLarge),
          ],
          RecordHistory(crate: crate, record: record),
        ],
      ),
    );
  }
}
