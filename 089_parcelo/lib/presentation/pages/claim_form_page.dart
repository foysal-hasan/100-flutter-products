import 'package:parcelo/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';

class ClaimFormPage extends StatefulWidget {
  const ClaimFormPage({super.key, required this.shipment});

  final Shipment shipment;

  @override
  State<ClaimFormPage> createState() => _ClaimFormPageState();
}

class _ClaimFormPageState extends State<ClaimFormPage> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  late ClaimKind _kind = ClaimKind.values.firstWhere(
    (kind) => _problem(kind) == null,
    orElse: () => ClaimKind.lost,
  );

  String? _problem(ClaimKind kind) => claimProblem(
    kind,
    widget.shipment,
    DateTime.now(),
    existing: context.read<CollectionCubit<Claim>>().items,
  );

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<Claim>>().add(
      Claim(
        id: newId(),
        shipmentId: widget.shipment.id,
        kind: _kind,
        amountCents: (double.parse(_amount.text) * 100).round(),
        description: _description.text.trim(),
        status: ClaimStatus.submitted,
        createdAt: DateTime.now(),
      ),
    );
    context
      ..pop<void>()
      ..toast('Claim sent to ${widget.shipment.carrier.label}');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final limit = maxClaimCents(_kind, widget.shipment);
    final canSubmit = _problem(_kind) == null && limit > 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Report a problem')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(widget.shipment.title, style: context.text.headlineSmall),
            Text(
              '${widget.shipment.carrier.label}, ${widget.shipment.code}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            RadioGroup<ClaimKind>(
              groupValue: _kind,
              onChanged: (kind) => setState(() => _kind = kind!),
              child: Card(
                child: Column(
                  children: [
                    for (final (i, kind) in ClaimKind.values.indexed) ...[
                      if (i > 0) const Divider(indent: 56),
                      RadioListTile(
                        value: kind,
                        enabled: _problem(kind) == null,
                        title: Text(kind.label),
                        subtitle: switch (_problem(kind)) {
                          final problem? => Text(problem),
                          null => null,
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (limit == 0)
              Text(
                'Add the value of this parcel first. Claims cannot be higher '
                'than its value.',
                style: TextStyle(color: context.colors.error),
              )
            else
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) =>
                    Validators.number(min: 0.01)(value) ??
                    (double.parse(value!) * 100 > limit
                        ? 'At most ${prefs.money(limit)}'
                        : null),
                decoration: InputDecoration(
                  labelText: 'Amount to claim',
                  helperText: 'Up to ${prefs.money(limit)}',
                ),
              ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              maxLines: 4,
              maxLength: 400,
              validator: (value) => (value ?? '').trim().length < 10
                  ? 'Describe it in at least 10 characters'
                  : null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What happened?',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: FilledButton(
          onPressed: canSubmit ? _submit : null,
          child: const Text('Send claim'),
        ),
      ),
    );
  }
}
