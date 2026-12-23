import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';

/// Editable track list with a sheet to add one track at a time.
class TracksEditor extends StatelessWidget {
  const TracksEditor({
    super.key,
    required this.tracks,
    required this.onChanged,
  });

  final List<Track> tracks;
  final ValueChanged<List<Track>> onChanged;

  Future<void> _add(BuildContext context) async {
    final track = await context.sheet<Track>(
      (_) => _TrackForm(side: tracks.lastOrNull?.side ?? 'A'),
    );
    if (track == null) return;
    final next = [...tracks, track];
    // Keeps the order within a side.
    onChanged([
      for (final side in const ['A', 'B', 'C', 'D'])
        ...next.where((t) => t.side == side),
    ]);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeader(
        tracks.isEmpty ? 'Tracks' : 'Tracks (${tracks.length})',
        actionLabel: 'Add track',
        onAction: () => _add(context),
      ),
      if (tracks.isEmpty)
        Text(
          'Add tracks to follow the needle on the turntable.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      for (final track in tracks)
        Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(track.side, style: context.text.labelLarge),
            ),
            Expanded(
              child: Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(Fmt.clock(Duration(seconds: track.seconds))),
            IconButton(
              tooltip: 'Remove ${track.title}',
              onPressed: () =>
                  onChanged(tracks.where((t) => t != track).toList()),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ],
        ),
    ],
  );
}

class _TrackForm extends StatefulWidget {
  const _TrackForm({required this.side});

  final String side;

  @override
  State<_TrackForm> createState() => _TrackFormState();
}

class _TrackFormState extends State<_TrackForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _length = TextEditingController();
  late String _side = widget.side;

  @override
  void dispose() {
    _title.dispose();
    _length.dispose();
    super.dispose();
  }

  /// Reads `m:ss`, or returns null when malformed or zero.
  static int? _seconds(String? value) {
    final match = RegExp(
      r'^(\d{1,2}):([0-5]\d)$',
    ).firstMatch(value?.trim() ?? '');
    if (match == null) return null;
    final total = int.parse(match[1]!) * 60 + int.parse(match[2]!);
    return total == 0 ? null : total;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      Track(
        side: _side,
        title: _title.text.trim(),
        seconds: _seconds(_length.text)!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Add track', style: context.text.titleLarge),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            for (final side in const ['A', 'B', 'C', 'D'])
              ButtonSegment(value: side, label: Text(side)),
          ],
          selected: {_side},
          onSelectionChanged: (v) => setState(() => _side = v.first),
        ),
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.words,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        TextFormField(
          controller: _length,
          keyboardType: TextInputType.datetime,
          validator: (v) => _seconds(v) == null ? 'Use minutes:seconds' : null,
          decoration: const InputDecoration(
            labelText: 'Length',
            hintText: '3:45',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Add')),
      ],
    ),
  );
}
