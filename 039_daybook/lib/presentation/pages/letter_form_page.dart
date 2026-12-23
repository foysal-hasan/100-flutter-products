import 'package:daybook/core/core.dart';

import '../../domain/letter.dart';

/// Writes and seals a letter. Sealed letters cannot be edited.
class LetterFormPage extends StatefulWidget {
  const LetterFormPage({super.key});

  @override
  State<LetterFormPage> createState() => _LetterFormPageState();
}

class _LetterFormPageState extends State<LetterFormPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  int _months = 6;
  DateTime? _custom;

  DateTime get _opensOn {
    final now = DateTime.now();
    if (_custom case final day?) return day;
    final last = DateTime(now.year, now.month + _months + 1, 0).day;
    return DateTime(now.year, now.month + _months, now.day.clamp(1, last));
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _opensOn,
      firstDate: DateTime(now.year, now.month, now.day + 1),
      lastDate: DateTime(now.year + 30),
    );
    if (day != null && mounted) setState(() => _custom = day);
  }

  Future<void> _seal() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Letter>>();
    final ok = await context.confirm(
      title: 'Seal until ${Fmt.date(_opensOn)}?',
      message: 'You cannot read or change the letter before then.',
      action: 'Seal',
    );
    if (!ok || !mounted) return;
    context
      ..pop<void>()
      ..toast('Letter sealed');
    await cubit.add(
      Letter(
        id: newId(),
        title: _title.text.trim(),
        body: _body.text.trim(),
        writtenAt: DateTime.now(),
        opensOn: _opensOn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('To future me')),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton.icon(
        onPressed: _seal,
        icon: const Icon(Icons.lock_clock_outlined),
        label: const Text('Seal the letter'),
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Open it in', style: context.text.titleSmall),
          const SizedBox(height: 8),
          ChoiceChips<int>(
            values: const [1, 3, 6, 12, 60, 0],
            selected: _custom == null ? _months : 0,
            labelOf: (m) => switch (m) {
              0 => 'Pick a day',
              1 => '1 month',
              12 => '1 year',
              60 => '5 years',
              _ => '$m months',
            },
            onSelected: (m) => m == 0
                ? _pick()
                : setState(() {
                    _months = m;
                    _custom = null;
                  }),
          ),
          const SizedBox(height: 8),
          Text(
            'It opens on ${Fmt.pattern('EEEE, d MMMM y', _opensOn)}.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _title,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.titleLarge,
            decoration: const InputDecoration(hintText: 'On the envelope'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _body,
            validator: Validators.required,
            minLines: 10,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.bodyLarge?.copyWith(height: 1.7),
            decoration: const InputDecoration(hintText: 'Dear me...'),
          ),
        ],
      ),
    ),
  );
}
