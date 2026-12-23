import 'package:flutter/services.dart';
import 'package:ridewave/core/core.dart';

import '../../domain/wallet.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final digits = CardRules.digits(_number.text);
    final (month, year) = CardRules.parseExpiry(_expiry.text)!;
    final saved = await context.read<CollectionCubit<PaymentMethod>>().add(
      PaymentMethod(
        id: newId(),
        kind: PaymentKind.card,
        brand: CardRules.brandOf(digits),
        last4: digits.substring(digits.length - 4),
        expiryMonth: month,
        expiryYear: year,
      ),
    );
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('Card added');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add a card')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([_number, _expiry]),
            builder: (context, _) => _CardPreview(
              number: CardRules.digits(_number.text),
              expiry: _expiry.text,
            ),
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _number,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.creditCardNumber],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(19),
            ],
            validator: CardRules.number,
            decoration: const InputDecoration(labelText: 'Card number'),
          ),
          const SizedBox(height: Gap.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiry,
                  keyboardType: TextInputType.datetime,
                  validator: (v) => CardRules.expiry(v, DateTime.now()),
                  decoration: const InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: (v) =>
                      (v ?? '').length < 3 ? 'Enter 3 or 4 digits' : null,
                  decoration: const InputDecoration(labelText: 'Security code'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Only the brand, last four digits and expiry are stored.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save card')),
        ],
      ),
    ),
  );
}

class _CardPreview extends StatelessWidget {
  const _CardPreview({required this.number, required this.expiry});

  final String number;
  final String expiry;

  @override
  Widget build(BuildContext context) {
    final padded = number.padRight(16, '•');
    final groups = [
      for (var i = 0; i < 16; i += 4) padded.substring(i, i + 4),
    ].join('  ');
    final style = context.text.titleMedium?.copyWith(color: Colors.white);
    return AspectRatio(
      aspectRatio: 1.75,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1F2937), Color(0xFF0B1220)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.contactless_rounded, color: Colors.white70),
                Text(CardRules.brandOf(number), style: style),
              ],
            ),
            FittedBox(
              child: Text(
                groups,
                style: context.text.headlineSmall?.copyWith(
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            Text(expiry.isEmpty ? 'MM/YY' : expiry, style: style),
          ],
        ),
      ),
    );
  }
}
