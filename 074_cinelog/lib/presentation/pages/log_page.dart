import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/viewing.dart';
import '../cubits/preferences_cubit.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';

/// Logs a viewing, or edits an [existing] one.
class LogPage extends StatefulWidget {
  const LogPage({super.key, required this.film, this.existing});

  final Film film;
  final Viewing? existing;

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  late final _review = TextEditingController(text: widget.existing?.review);
  late final _companions = TextEditingController(
    text: widget.existing?.companions,
  );
  late final _tags = TextEditingController(
    text: widget.existing?.tags.join(', '),
  );
  late double _stars = widget.existing?.stars ?? 0;
  late DateTime _date = widget.existing?.on ?? DateTime.now();
  late Venue _venue =
      widget.existing?.venue ??
      context.read<PreferencesCubit>().state.usualVenue;
  late bool _spoilers = widget.existing?.hasSpoilers ?? false;

  @override
  void dispose() {
    _review.dispose();
    _companions.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      // A film cannot be watched before its release.
      firstDate: widget.film.releasedOn.dateOnly,
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    final film = widget.film;
    final existing = widget.existing;
    final viewing = Viewing(
      id: existing?.id ?? newId(),
      filmId: film.id,
      on: _date,
      stars: _stars,
      review: _review.text.trim(),
      hasSpoilers: _spoilers && _review.text.trim().isNotEmpty,
      venue: _venue,
      companions: _companions.text.trim(),
      tags: Viewing.parseTags(_tags.text),
    );
    final cubit = context.store<Viewing>();
    existing == null ? cubit.add(viewing) : cubit.update(viewing);
    if (film.onWatchlist) {
      context.store<Film>().update(film.toggledWatchlist(DateTime.now()));
    }
    context
      ..pop<void>()
      ..toast(existing == null ? 'Saved to your diary' : 'Entry updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'Log a film' : 'Edit entry'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(
        onPressed: _stars == 0 ? null : _save,
        child: Text(_stars == 0 ? 'Choose a rating' : 'Save to diary'),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        FilmRow(widget.film),
        const SizedBox(height: Gap.lg),
        Center(
          child: StarInput(
            value: _stars,
            onChanged: (stars) => setState(() => _stars = stars),
          ),
        ),
        const SizedBox(height: Gap.sm),
        Text(
          _stars == 0
              ? 'Tap or drag, half stars count'
              : '${starsLabel(_stars)} stars',
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        TextField(
          controller: _review,
          minLines: 4,
          maxLines: 8,
          maxLength: Viewing.maxReview,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'What stayed with you?'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('My review contains spoilers'),
          value: _spoilers,
          onChanged: (v) => setState(() => _spoilers = v),
        ),
        const SizedBox(height: Gap.sm),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.event_rounded),
          label: Text('Watched ${Fmt.date(_date)}'),
        ),
        const SizedBox(height: Gap.lg),
        ChoiceChips<Venue>(
          values: Venue.values,
          selected: _venue,
          labelOf: (v) => v.label,
          onSelected: (v) => setState(() => _venue = v),
        ),
        const SizedBox(height: Gap.lg),
        TextField(
          controller: _companions,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'With',
            hintText: 'Mina, Joel',
          ),
        ),
        const SizedBox(height: Gap.md),
        TextField(
          controller: _tags,
          decoration: const InputDecoration(
            labelText: 'Tags, separated by commas',
            hintText: 'comfort, rainy day',
          ),
        ),
      ],
    ),
  );
}
