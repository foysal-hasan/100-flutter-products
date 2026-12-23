import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import '../market_scope.dart';
import '../widgets/form_fields.dart';

/// Creates a listing or edits [home]. Price and status changes are audited.
class ListingFormPage extends StatefulWidget {
  const ListingFormPage({super.key, this.home});

  final Property? home;

  @override
  State<ListingFormPage> createState() => _ListingFormPageState();
}

class _ListingFormPageState extends State<ListingFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.home?.title);
  late final _price = TextEditingController(
    text: widget.home == null ? '' : '${widget.home!.price}',
  );
  late final _size = TextEditingController(
    text: widget.home == null ? '' : '${widget.home!.sqft}',
  );
  late final _year = TextEditingController(
    text: widget.home == null ? '' : '${widget.home!.year}',
  );
  late final _fee = TextEditingController(
    text: '${widget.home?.monthlyFee ?? 0}',
  );
  late final _description = TextEditingController(
    text: widget.home?.description,
  );
  late PropertyType _type = widget.home?.type ?? PropertyType.house;
  late String _area = widget.home?.area ?? areas.first;
  late String _agent =
      widget.home?.agentId ?? Market.read(context).agents.first.id;
  late ListingStatus _status = widget.home?.status ?? ListingStatus.draft;
  late int _beds = widget.home?.beds ?? 2;
  late int _baths = widget.home?.baths ?? 1;
  late Set<String> _features = {...?widget.home?.features};

  @override
  void dispose() {
    for (final c in [_title, _price, _size, _year, _fee, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(TextEditingController c) =>
      double.parse(c.text.trim().replaceAll(',', '')).round();

  void _save() {
    if (!_form.currentState!.validate()) {
      context.toast('Check the marked fields');
      return;
    }
    final now = DateTime.now();
    final actor = Market.read(context).myName;
    final old = widget.home;
    final cubit = context.read<CollectionCubit<Property>>();
    if (old == null) {
      // New homes start near the middle of the map until they are placed.
      final spread = now.millisecond / 1000;
      cubit.add(
        Property(
          id: newId(),
          title: _title.text.trim(),
          area: _area,
          type: _type,
          beds: _beds,
          baths: _baths,
          sqft: _int(_size),
          year: _int(_year),
          monthlyFee: _int(_fee),
          description: _description.text.trim(),
          features: _features.toList(),
          agentId: _agent,
          status: _status,
          x: 0.35 + spread * 0.3,
          y: 0.45 + spread * 0.2,
          prices: [PricePoint(now, _int(_price))],
        ).logged(
          now,
          actor,
          _status == ListingStatus.draft ? 'created a draft' : 'published it',
        ),
      );
    } else {
      final edited = old.copyWith(
        title: _title.text.trim(),
        area: _area,
        type: _type,
        beds: _beds,
        baths: _baths,
        sqft: _int(_size),
        year: _int(_year),
        monthlyFee: _int(_fee),
        description: _description.text.trim(),
        features: _features.toList(),
        agentId: _agent,
      );
      final logged = edited == old
          ? edited
          : edited.logged(now, actor, 'edited the details');
      cubit.update(
        logged
            .reprice(_int(_price), actor, now)
            .changeStatus(_status, actor, now),
      );
    }
    context
      ..pop<void>()
      ..toast('Listing saved');
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.home == null ? 'New listing' : 'Edit listing'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _save,
            child: const Text('Save listing'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Gap.lg,
            children: [
              TextFormField(
                controller: _title,
                validator: Validators.required,
                decoration: const InputDecoration(labelText: 'Street address'),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: NumberField(_price, 'Asking price', 10000, 50000000),
                  ),
                  Expanded(
                    child: DropdownButtonFormField<ListingStatus>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        for (final s in ListingStatus.values)
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                      onChanged: (s) => setState(() => _status = s!),
                    ),
                  ),
                ],
              ),
              ChoiceChips<PropertyType>(
                values: PropertyType.values,
                selected: _type,
                labelOf: (t) => t.label,
                onSelected: (t) => setState(() => _type = t),
              ),
              Row(
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: PickerField('Area', _area, {
                      for (final a in areas) a: a,
                    }, (v) => setState(() => _area = v)),
                  ),
                  Expanded(
                    child: PickerField('Agent', _agent, {
                      for (final a in market.agents) a.id: a.name,
                    }, (v) => setState(() => _agent = v)),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: NumberField(_size, 'Size, sq ft', 100, 50000),
                  ),
                  Expanded(
                    child: NumberField(
                      _year,
                      'Year built',
                      1700,
                      DateTime.now().year + 2,
                    ),
                  ),
                  Expanded(child: NumberField(_fee, 'Fee/month', 0, 20000)),
                ],
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Bedrooms'),
                      trailing: QuantityStepper(
                        value: _beds,
                        max: 10,
                        onChanged: (v) => setState(() => _beds = v),
                      ),
                    ),
                    const Divider(indent: 16),
                    ListTile(
                      title: const Text('Bathrooms'),
                      trailing: QuantityStepper(
                        value: _baths,
                        max: 10,
                        onChanged: (v) => setState(() => _baths = v),
                      ),
                    ),
                  ],
                ),
              ),
              TextFormField(
                controller: _description,
                validator: Validators.required,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                ),
              ),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  for (final f in features)
                    FilterChip(
                      label: Text(
                        f,
                        style: TextStyle(
                          color: _features.contains(f)
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: _features.contains(f),
                      onSelected: (on) => setState(
                        () => _features = on
                            ? {..._features, f}
                            : ({..._features}..remove(f)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
