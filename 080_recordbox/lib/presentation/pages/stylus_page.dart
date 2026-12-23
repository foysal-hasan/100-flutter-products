import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';

/// Wear of the fitted stylus and the ones before it.
class StylusPage extends StatelessWidget {
  const StylusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final current = crate.stylus;
    final older = crate.styli.where((s) => s != current).toList()
      ..sort((a, b) => b.fittedAt.compareTo(a.fittedAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Stylus')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (current == null)
            const EmptyState(
              icon: Icons.straighten_rounded,
              title: 'No stylus fitted',
              message: 'Add yours to count its playing hours.',
            )
          else
            _WearCard(stylus: current, spins: crate.spins),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => context.sheet<void>((_) => const _StylusForm()),
            child: Text(current == null ? 'Add stylus' : 'Fit a new stylus'),
          ),
          const SizedBox(height: 16),
          Text(
            'Hours come from the spins you log. A worn stylus dulls the sound '
            'and damages grooves.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (older.isNotEmpty) const SectionHeader('Earlier'),
          for (final stylus in older)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(stylus.name),
              subtitle: Text('Fitted ${Fmt.date(stylus.fittedAt)}'),
            ),
        ],
      ),
    );
  }
}

class _WearCard extends StatelessWidget {
  const _WearCard({required this.stylus, required this.spins});

  final Stylus stylus;
  final List<Spin> spins;

  @override
  Widget build(BuildContext context) {
    final wear = stylus.wear(spins);
    final hours = stylus.hoursUsed(spins);
    final left = stylus.lifeHours - hours;
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          ProgressRing(
            value: wear,
            size: 176,
            thickness: 14,
            color: wear >= 0.9 ? context.colors.error : context.colors.primary,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${hours.round()} h', style: context.text.headlineLarge),
                Text('of ${stylus.lifeHours}'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(stylus.name, style: context.text.titleLarge),
          Text(
            'Fitted ${Fmt.date(stylus.fittedAt)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            left <= 0
                ? 'Past its life. Replace it before the next record.'
                : 'About ${left.round()} hours left',
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(
              color: wear >= 0.9 ? context.colors.error : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _StylusForm extends StatefulWidget {
  const _StylusForm();

  @override
  State<_StylusForm> createState() => _StylusFormState();
}

class _StylusFormState extends State<_StylusForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _life = TextEditingController(text: '500');
  final _prior = TextEditingController(text: '0');

  @override
  void dispose() {
    _name.dispose();
    _life.dispose();
    _prior.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<Stylus>>().add(
      Stylus(
        id: newId(),
        name: _name.text.trim(),
        fittedAt: DateTime.now(),
        lifeHours: double.parse(_life.text.trim()).round(),
        priorHours: double.parse(_prior.text.trim()).round(),
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('New stylus', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Make and model'),
        ),
        TextFormField(
          controller: _life,
          keyboardType: TextInputType.number,
          validator: Validators.number(min: 1, max: 5000),
          decoration: const InputDecoration(
            labelText: 'Rated life in hours',
            helperText: 'Often 500 for elliptical, 1000 for line contact',
          ),
        ),
        TextFormField(
          controller: _prior,
          keyboardType: TextInputType.number,
          validator: Validators.number(min: 0, max: 5000),
          decoration: const InputDecoration(labelText: 'Hours already on it'),
        ),
        FilledButton(onPressed: _save, child: const Text('Fit stylus')),
      ],
    ),
  );
}
