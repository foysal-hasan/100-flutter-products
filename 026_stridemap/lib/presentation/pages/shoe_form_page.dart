import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/shoe_card.dart';

class ShoeFormPage extends StatefulWidget {
  const ShoeFormPage({super.key, this.shoe});

  final Shoe? shoe;

  @override
  State<ShoeFormPage> createState() => _ShoeFormPageState();
}

class _ShoeFormPageState extends State<ShoeFormPage> {
  static const _colors = [
    0xFFF97316,
    0xFFEF4444,
    0xFFEC4899,
    0xFF8B5CF6,
    0xFF3B82F6,
    0xFF14B8A6,
    0xFFA3E635,
    0xFF6B7280,
  ];

  final _form = GlobalKey<FormState>();
  late final _unit = context.read<PrefsCubit>().state.unit;
  late final _name = TextEditingController(text: widget.shoe?.name);
  late final _brand = TextEditingController(text: widget.shoe?.brand);
  late final _start = TextEditingController(
    text: _unit.fromKm(widget.shoe?.startKm ?? 0).round().toString(),
  );
  late final _limit = TextEditingController(
    text: _unit.fromKm(widget.shoe?.limitKm ?? 700).round().toString(),
  );
  late int _color = widget.shoe?.color ?? _colors.first;

  @override
  void dispose() {
    for (final c in [_name, _brand, _start, _limit]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final shoe = Shoe(
      id: widget.shoe?.id ?? newId(),
      name: _name.text.trim(),
      brand: _brand.text.trim(),
      color: _color,
      startKm: _unit.toKm(double.parse(_start.text)),
      limitKm: _unit.toKm(double.parse(_limit.text)),
      retired: widget.shoe?.retired ?? false,
    );
    final cubit = context.read<CollectionCubit<Shoe>>();
    context.pop<void>();
    await (widget.shoe == null ? cubit.add(shoe) : cubit.update(shoe));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.shoe == null ? 'Add shoes' : 'Edit shoes'),
    ),
    bottomNavigationBar: BottomAction(label: 'Save shoes', onPressed: _save),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: SizedBox(
              width: 188,
              height: 120,
              child: CustomPaint(painter: ShoePainter(Color(_color))),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final color in _colors)
                Semantics(
                  button: true,
                  selected: color == _color,
                  label: 'Colour ${_colors.indexOf(color) + 1}',
                  child: InkResponse(
                    onTap: () => setState(() => _color = color),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(color),
                      child: color == _color
                          ? const Icon(Icons.check_rounded, size: 18)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _brand,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Brand'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Model'),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _start,
                  keyboardType: TextInputType.number,
                  validator: Validators.number(min: 0, max: 5000),
                  decoration: InputDecoration(
                    labelText: 'Already used',
                    suffixText: _unit.label,
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _limit,
                  keyboardType: TextInputType.number,
                  validator: Validators.number(min: 50, max: 5000),
                  decoration: InputDecoration(
                    labelText: 'Replace after',
                    suffixText: _unit.label,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
