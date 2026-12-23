import 'package:flutter/services.dart';
import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/payment_card.dart';
import '../widgets/card_art.dart';

class CardFormPage extends StatefulWidget {
  const CardFormPage({super.key});

  @override
  State<CardFormPage> createState() => _CardFormPageState();
}

class _CardFormPageState extends State<CardFormPage> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();
  late final _holder = TextEditingController(
    text: context.read<AccountCubit>().state.user?.name,
  );

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvc.dispose();
    _holder.dispose();
    super.dispose();
  }

  void _refresh(String _) => setState(() {});

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<PaymentCard>>();
    final digits = CardRules.digits(_number.text);
    final (month, year) = CardRules.parseExpiry(_expiry.text)!;
    context.pop<void>();
    await cubit.add(
      PaymentCard(
        id: newId(),
        network: CardRules.networkOf(digits),
        last4: digits.substring(digits.length - 4),
        holder: _holder.text.trim(),
        expiryMonth: month,
        expiryYear: year,
        isDefault: cubit.items.every((c) => !c.isDefault),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New card')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          CardArt(
            network: CardRules.networkOf(_number.text),
            number: _number.text.isEmpty
                ? '••••  ••••  ••••  ••••'
                : _number.text,
            holder: _holder.text.isEmpty ? 'Your name' : _holder.text,
            expiry: _expiry.text.isEmpty ? 'MM/YY' : _expiry.text,
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _number,
            onChanged: _refresh,
            validator: CardRules.number,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(19),
              const _GroupedDigits(),
            ],
            decoration: const InputDecoration(
              labelText: 'Card number',
              hintText: '4242 4242 4242 4242',
            ),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiry,
                  onChanged: _refresh,
                  validator: (v) => CardRules.expiry(v, Clock.now()),
                  keyboardType: TextInputType.datetime,
                  inputFormatters: [LengthLimitingTextInputFormatter(5)],
                  decoration: const InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _cvc,
                  obscureText: true,
                  validator: (v) =>
                      (v?.length ?? 0) < 3 ? '3 or 4 digits' : null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(labelText: 'CVC'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _holder,
            onChanged: _refresh,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name on card'),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            'Only the last four digits are saved. The number and CVC never '
            'leave this form.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          FilledButton(onPressed: _save, child: const Text('Save card')),
        ],
      ),
    ),
  );
}

/// Inserts a space after every fourth digit.
class _GroupedDigits extends TextInputFormatter {
  const _GroupedDigits();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text;
    final grouped = [
      for (var i = 0; i < digits.length; i += 4)
        digits.substring(i, i + 4 > digits.length ? digits.length : i + 4),
    ].join(' ');
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: grouped.length),
    );
  }
}
