import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';

/// Adds a station by stream address, or edits one the user added.
class StationFormPage extends StatefulWidget {
  const StationFormPage({super.key, this.station});

  final Station? station;

  @override
  State<StationFormPage> createState() => _StationFormPageState();
}

class _StationFormPageState extends State<StationFormPage> {
  static const _colors = [
    0xFF0EA5E9,
    0xFF059669,
    0xFFB45309,
    0xFFDC2626,
    0xFFDB2777,
    0xFF7C3AED,
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.station?.name);
  late final _url = TextEditingController(text: widget.station?.streamUrl);
  late final _frequency = TextEditingController(
    text: widget.station?.megahertz,
  );
  late final _tagline = TextEditingController(text: widget.station?.tagline);
  late String? _city = widget.station?.city;
  late String? _genre = widget.station?.genre;
  late int _color = widget.station?.color ?? _colors.first;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _frequency.dispose();
    _tagline.dispose();
    super.dispose();
  }

  static String? _urlError(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    return uri != null && uri.isScheme('https') && uri.host.contains('.')
        ? null
        : 'Enter a stream address starting with https://';
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Station>>();
    final station = Station(
      id: widget.station?.id ?? newId(),
      name: _name.text.trim(),
      city: _city!,
      genre: _genre!,
      frequency: FmBand.clamp(double.parse(_frequency.text.trim())),
      color: _color,
      tagline: _tagline.text.trim(),
      streamUrl: _url.text.trim(),
      presetSlot: widget.station?.presetSlot,
      isCustom: true,
    );
    widget.station == null ? cubit.add(station) : cubit.update(station);
    context
      ..pop<void>()
      ..toast('${station.name} is on your dial at ${station.megahertz}');
  }

  void _delete() {
    final cubit = context.read<CollectionCubit<Station>>();
    final station = widget.station!;
    if (station.isPreset) {
      Presets.toggle(cubit.items, station).forEach(cubit.update);
    }
    cubit.remove(station.id);
    context.undoable(
      '${station.name} removed',
      () => cubit.add(station.withSlot(null)),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final air = context.watchAir();
    final genres = {for (final s in air.stations) s.genre}.toList()..sort();
    final cities = [for (final c in air.cities) c.id]..sort();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.station == null ? 'Add a station' : 'Edit station'),
        actions: [
          if (widget.station != null)
            IconButton(
              tooltip: 'Delete station',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Station name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              validator: _urlError,
              decoration: const InputDecoration(labelText: 'Stream address'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _frequency,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) =>
                  FmBand.problem(v, air.stations, exceptId: widget.station?.id),
              decoration: const InputDecoration(
                labelText: 'Place on the dial',
                helperText: 'Any free spot from 87.5 to 108.0',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _city,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'City'),
              items: [
                for (final c in cities)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (c) => setState(() => _city = c),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _genre,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Genre'),
              items: [
                for (final g in genres)
                  DropdownMenuItem(value: g, child: Text(g)),
              ],
              onChanged: (g) => setState(() => _genre = g),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _tagline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 18),
            Row(
              spacing: 12,
              children: [
                for (final color in _colors)
                  Semantics(
                    button: true,
                    selected: _color == color,
                    label: 'Colour ${_colors.indexOf(color) + 1}',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _color = color),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(color),
                        child: _color == color
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            FilledButton(onPressed: _save, child: const Text('Save station')),
          ],
        ),
      ),
    );
  }
}
