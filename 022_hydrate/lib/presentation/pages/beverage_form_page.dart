import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../widgets/beverage_style.dart';

class BeverageFormPage extends StatefulWidget {
  const BeverageFormPage({super.key, this.beverage});

  final Beverage? beverage;

  @override
  State<BeverageFormPage> createState() => _BeverageFormPageState();
}

class _BeverageFormPageState extends State<BeverageFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.beverage?.name);
  late final _caffeine = TextEditingController(
    text: _text(widget.beverage?.caffeine ?? 0),
  );
  late final _sugar = TextEditingController(
    text: _text(widget.beverage?.sugar ?? 0),
  );
  late double _factor = widget.beverage?.factor ?? 0.95;
  late String _icon = widget.beverage?.icon ?? beverageIcons.keys.first;
  late int _color = widget.beverage?.color ?? beverageColors[1];

  static String _text(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  void dispose() {
    _name.dispose();
    _caffeine.dispose();
    _sugar.dispose();
    super.dispose();
  }

  String? _nameProblem(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final taken = context.read<CollectionCubit<Beverage>>().items.any(
      (b) => b.id != widget.beverage?.id && b.name.toLowerCase() == name,
    );
    return taken ? 'You already have this drink' : null;
  }

  Beverage get _value => Beverage(
    id: widget.beverage?.id ?? newId(),
    name: _name.text.trim(),
    factor: _factor,
    icon: _icon,
    color: _color,
    caffeine: double.tryParse(_caffeine.text) ?? 0,
    sugar: double.tryParse(_sugar.text) ?? 0,
    custom: true,
    archived: widget.beverage?.archived ?? false,
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final library = context.read<CollectionCubit<Beverage>>();
    widget.beverage == null ? library.add(_value) : library.update(_value);
    context
      ..pop<void>()
      ..toast('${_name.text.trim()} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.beverage == null ? 'New drink' : 'Edit drink'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(child: BeverageBadge(_value, size: 88)),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            validator: _nameProblem,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            '${Fmt.percent(_factor)} of the volume counts',
            style: context.text.titleSmall,
          ),
          Slider(
            value: _factor,
            divisions: 20,
            onChanged: (v) => setState(() => _factor = v),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _caffeine,
                  keyboardType: TextInputType.number,
                  validator: Validators.number(min: 0, max: 500),
                  decoration: const InputDecoration(
                    labelText: 'Caffeine',
                    helperText: 'mg per 100 ml',
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _sugar,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.number(min: 0, max: 100),
                  decoration: const InputDecoration(
                    labelText: 'Sugar',
                    helperText: 'g per 100 ml',
                  ),
                ),
              ),
            ],
          ),
          const SectionHeader('Look'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final MapEntry(:key, :value) in beverageIcons.entries)
                IconButton(
                  tooltip: 'Icon $key',
                  isSelected: key == _icon,
                  style: IconButton.styleFrom(
                    fixedSize: const Size(48, 48),
                    backgroundColor: key == _icon
                        ? Color(_color).withValues(alpha: 0.18)
                        : context.colors.surfaceContainerLow,
                    foregroundColor: key == _icon
                        ? Color(_color)
                        : context.colors.onSurfaceVariant,
                  ),
                  onPressed: () => setState(() => _icon = key),
                  icon: Icon(value),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Wrap(
            spacing: Gap.md,
            children: [
              for (final (i, color) in beverageColors.indexed)
                Semantics(
                  button: true,
                  label: 'Colour ${i + 1}',
                  child: GestureDetector(
                    onTap: () => setState(() => _color = color),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(color),
                      child: color == _color
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save drink')),
    ),
  );
}
