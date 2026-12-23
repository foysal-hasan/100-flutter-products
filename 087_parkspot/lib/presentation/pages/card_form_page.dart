import 'package:flutter/services.dart';
import 'package:parkspot/core/core.dart';

import '../../domain/wallet.dart';

class CardFormPage extends StatefulWidget {
  const CardFormPage({super.key});

  @override
  State<CardFormPage> createState() => _CardFormPageState();
}

class _CardFormPageState extends State<CardFormPage> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _code = TextEditingController();
  late final _holder = TextEditingController(
    text: context.read<AccountCubit>().state.user?.name,
  );

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _code.dispose();
    _holder.dispose();
    super.dispose();
  }

  String? _expiryError(String? value) {
    final expiry = parseExpiry(value ?? '');
    if (expiry == null) return 'Use MM/YY';
    return DateTime.now().isBefore(DateTime(expiry.year, expiry.month + 1))
        ? null
        : 'This card has expired';
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<PaymentCard>>();
    final digits = _number.text.replaceAll(RegExp(r'\D'), '');
    final expiry = parseExpiry(_expiry.text)!;
    cubit.add(
      PaymentCard(
        id: newId(),
        holder: _holder.text.trim(),
        last4: digits.substring(digits.length - 4),
        expiryMonth: expiry.month,
        expiryYear: expiry.year,
        isDefault: cubit.items.isEmpty,
      ),
    );
    context
      ..pop<void>()
      ..toast('Card added');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add card')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([_number, _expiry, _holder]),
            builder: (context, _) => _CardFace(
              number: _number.text,
              expiry: _expiry.text,
              holder: _holder.text,
            ),
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _number,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(19),
              const _GroupFormatter(every: 4, separator: ' '),
            ],
            validator: (v) =>
                isCardNumber(v ?? '') ? null : 'Check the card number',
            decoration: const InputDecoration(labelText: 'Card number'),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiry,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                    const _GroupFormatter(every: 2, separator: '/'),
                  ],
                  validator: _expiryError,
                  decoration: const InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _code,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: (v) =>
                      (v?.length ?? 0) >= 3 ? null : '3 or 4 digits',
                  decoration: const InputDecoration(labelText: 'Security code'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _holder,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name on card'),
          ),
          const SizedBox(height: 14),
          Text(
            'Demo form. Use test number 4000 0566 5566 5556. Only the last '
            'four digits and the expiry are kept.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: FilledButton(onPressed: _save, child: const Text('Save card')),
    ),
  );
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.number,
    required this.expiry,
    required this.holder,
  });

  final String number;
  final String expiry;
  final String holder;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.75,
    child: ArtTile(
      color: const Color(0xFF1D3FA8),
      radius: 20,
      seed: 3,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: DefaultTextStyle(
          style: context.text.titleMedium!.copyWith(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.contactless_rounded, color: Colors.white),
              const Spacer(),
              FittedBox(
                child: Text(
                  number.isEmpty ? '0000 0000 0000 0000' : number,
                  style: context.text.headlineSmall?.copyWith(
                    color: Colors.white.withValues(
                      alpha: number.isEmpty ? 0.5 : 1,
                    ),
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      holder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(expiry.isEmpty ? 'MM/YY' : expiry),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Inserts [separator] after every [every] digits while typing.
class _GroupFormatter extends TextInputFormatter {
  const _GroupFormatter({required this.every, required this.separator});

  final int every;
  final String separator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && i % every == 0) buffer.write(separator);
      buffer.write(text[i]);
    }
    return TextEditingValue(
      text: '$buffer',
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}
