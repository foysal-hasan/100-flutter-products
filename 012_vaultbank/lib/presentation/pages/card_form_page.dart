import 'package:vaultbank/core/core.dart';

import '../../domain/bank_card.dart';
import '../bank_context.dart';
import '../widgets/card_face.dart';
import '../widgets/fields.dart';
import 'card_page.dart';

/// Creates a virtual card or orders a plastic one.
class CardFormPage extends StatefulWidget {
  const CardFormPage({super.key});

  @override
  State<CardFormPage> createState() => _CardFormPageState();
}

class _CardFormPageState extends State<CardFormPage> {
  static const _colors = [
    0xFF14213D,
    0xFF0B6E6E,
    0xFF7A2E4D,
    0xFF4B3F8F,
    0xFF8A5A12,
    0xFF2F5D3A,
  ];

  /// Working cards one customer can hold.
  static const _maxCards = 5;

  final _form = GlobalKey<FormState>();
  final _label = TextEditingController(text: 'Subscriptions');
  final _number = newCardNumber();
  int _color = _colors[3];
  bool _virtual = true;
  double _limit = 200;
  String? _accountId;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  BankCard _card(String accountId) => BankCard(
    id: _number,
    label: _label.text.trim().isEmpty ? 'New card' : _label.text.trim(),
    number: _number,
    expiry: DateTime(DateTime.now().year + 4, DateTime.now().month + 1, 0),
    accountId: accountId,
    monthlyLimit: _limit,
    color: _color,
    isVirtual: _virtual,
    allowsContactless: !_virtual,
    allowsCash: !_virtual,
  );

  Future<void> _create(String accountId) async {
    if (!_form.currentState!.validate()) return;
    final card = _card(accountId);
    final cubit = context.read<CollectionCubit<BankCard>>();
    if (!await cubit.add(card) || !mounted) return;
    context
      ..toast(
        _virtual
            ? '${card.label} is ready to use'
            : '${card.label} is on its way, 3 to 5 working days',
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final account = bank.account(_accountId) ?? bank.accounts.firstOrNull;
    final active = bank.cards.where((c) => !c.isCancelled).length;
    if (account == null || active >= _maxCards) {
      return Scaffold(
        appBar: AppBar(title: const Text('New card')),
        body: const EmptyState(
          icon: Icons.credit_card_outlined,
          title: 'You have the most cards we allow',
          message: 'You can hold $_maxCards working cards at once.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('New card')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            ListenableBuilder(
              listenable: _label,
              builder: (_, _) => CardFace(_card(account.id)),
            ),
            const SizedBox(height: Gap.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                for (final (i, c) in _colors.indexed)
                  Semantics(
                    button: true,
                    selected: c == _color,
                    label: 'Colour ${i + 1}',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _color = c),
                      child: CircleAvatar(
                        radius: 19,
                        backgroundColor: Color(c),
                        child: c == _color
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
            const SizedBox(height: Gap.lg),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Virtual')),
                ButtonSegment(value: false, label: Text('Plastic')),
              ],
              selected: {_virtual},
              onSelectionChanged: (v) => setState(() => _virtual = v.first),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              _virtual
                  ? 'Works online straight away. Cancel it any time.'
                  : 'Arrives by post in 3 to 5 working days.',
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _label,
              maxLength: 18,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Card name'),
            ),
            AccountPicker(
              label: 'Paid from',
              accounts: bank.accounts,
              selected: account,
              onSelected: (id) => setState(() => _accountId = id),
            ),
            const SizedBox(height: Gap.lg),
            Text(
              'Monthly limit ${Fmt.money(_limit, decimals: 0)}',
              style: context.text.titleSmall,
            ),
            Slider(
              value: _limit,
              min: 50,
              max: 2000,
              divisions: 39,
              label: Fmt.money(_limit, decimals: 0),
              onChanged: (value) => setState(() => _limit = value),
            ),
            const SizedBox(height: Gap.sm),
            FilledButton(
              onPressed: () => _create(account.id),
              child: Text(_virtual ? 'Create card' : 'Order card'),
            ),
          ],
        ),
      ),
    );
  }
}
