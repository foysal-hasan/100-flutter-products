import 'package:starchart/core/core.dart';

import '../../domain/site.dart';
import '../sky_context.dart';

class SiteFormPage extends StatefulWidget {
  const SiteFormPage({super.key, this.site});

  final Site? site;

  @override
  State<SiteFormPage> createState() => _SiteFormPageState();
}

class _SiteFormPageState extends State<SiteFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.site?.name);
  late final _latitude = TextEditingController(
    text: widget.site?.latitude.toString(),
  );
  late final _longitude = TextEditingController(
    text: widget.site?.longitude.toString(),
  );
  late int _offset =
      widget.site?.utcOffsetMinutes ?? DateTime.now().timeZoneOffset.inMinutes;
  late int _darkness = widget.site?.darkness ?? 5;

  static const _bortle = [
    'Pristine, the Milky Way casts shadows',
    'Truly dark countryside',
    'Rural sky, some glow on the horizon',
    'Edge of the countryside',
    'Suburban sky, faint Milky Way',
    'Bright suburb',
    'Suburb close to a city',
    'City sky, few constellations complete',
    'Inner city, only the brightest stars',
  ];

  @override
  void dispose() {
    _name.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final site = Site(
      id: widget.site?.id ?? newId(),
      name: _name.text.trim(),
      latitude: double.parse(_latitude.text.trim()),
      longitude: double.parse(_longitude.text.trim()),
      utcOffsetMinutes: _offset,
      darkness: _darkness,
    );
    final cubit = context.read<CollectionCubit<Site>>();
    widget.site == null ? cubit.add(site) : cubit.update(site);
    context.pop();
  }

  void _delete() {
    if (context.read<CollectionCubit<Site>>().items.length < 2) {
      context.toast('Keep at least one site');
      return;
    }
    context
      ..removeWithUndo(widget.site!, '${widget.site!.name} deleted')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    const signed = TextInputType.numberWithOptions(signed: true, decimal: true);
    final offsets = {
      for (var m = -12 * 60; m <= 14 * 60; m += 60) m,
      -210,
      210,
      270,
      330,
      345,
      390,
      570,
      _offset,
    }.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.site == null ? 'New site' : 'Edit site'),
        actions: [
          if (widget.site != null)
            IconButton(
              tooltip: 'Delete site',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latitude,
                    keyboardType: signed,
                    validator: Validators.number(min: -90, max: 90),
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      helperText: 'South is negative',
                    ),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _longitude,
                    keyboardType: signed,
                    validator: Validators.number(min: -180, max: 180),
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      helperText: 'West is negative',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _offset,
              decoration: const InputDecoration(
                labelText: 'Clock',
                helperText: 'Change it when daylight saving starts or ends',
              ),
              items: [
                for (final m in offsets)
                  DropdownMenuItem(
                    value: m,
                    child: Text(
                      Site(
                        id: '',
                        name: '',
                        latitude: 0,
                        longitude: 0,
                        utcOffsetMinutes: m,
                      ).offsetLabel,
                    ),
                  ),
              ],
              onChanged: (v) => _offset = v ?? _offset,
            ),
            const SectionHeader('How dark is it?'),
            Text('Bortle $_darkness', style: context.text.titleMedium),
            Text(_bortle[_darkness - 1], style: context.text.bodyMedium),
            Slider(
              value: _darkness.toDouble(),
              min: 1,
              max: 9,
              divisions: 8,
              onChanged: (v) => setState(() => _darkness = v.round()),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save site')),
          ],
        ),
      ),
    );
  }
}
