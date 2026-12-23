import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../../domain/password.dart';
import '../cubits/vault_controller.dart';
import '../widgets/field_row.dart';
import '../widgets/generated_text.dart';
import '../widgets/vault_widgets.dart';
import 'item_form_page.dart';
import '../widgets/generator_controls.dart';

enum _Mode {
  password('Password'),
  passphrase('Passphrase'),
  pin('PIN');

  const _Mode(this.label);

  final String label;
}

class GeneratorPage extends StatefulWidget {
  const GeneratorPage({super.key});

  @override
  State<GeneratorPage> createState() => _GeneratorPageState();
}

class _GeneratorPageState extends State<GeneratorPage> {
  static const _keep = 5;

  _Mode _mode = _Mode.password;
  GeneratorOptions _options = const GeneratorOptions();
  PassphraseOptions _phrase = const PassphraseOptions();
  int _pinLength = 6;
  late String _value = _generate();

  /// Earlier values of this session, newest first. Never stored.
  final _recent = <String>[];

  String _generate() => switch (_mode) {
    _Mode.password => generatePassword(_options),
    _Mode.passphrase => generatePassphrase(_phrase),
    _Mode.pin => generatePin(_pinLength),
  };

  double? get _bits => switch (_mode) {
    _Mode.password => null,
    _Mode.passphrase => _phrase.bits,
    _Mode.pin => _pinLength * 3.3219,
  };

  void _refresh() => setState(() => _value = _generate());

  void _again() => setState(() {
    _recent.insert(0, _value);
    if (_recent.length > _keep) _recent.removeLast();
    _value = _generate();
  });

  void _apply(GeneratorOptions options) {
    if (options.sets.isEmpty) {
      context.toast('Keep at least one character type');
      return;
    }
    _options = options;
    _refresh();
  }

  void _applyPhrase(PassphraseOptions options) {
    _phrase = options;
    _refresh();
  }

  void _copy(String text) {
    VaultController.of(context).copyText(text);
    context.toast(copiedMessage(context, _mode.label));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Generator')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        SegmentedButton<_Mode>(
          showSelectedIcon: false,
          segments: [
            for (final mode in _Mode.values)
              ButtonSegment(value: mode, label: Text(mode.label)),
          ],
          selected: {_mode},
          onSelectionChanged: (v) {
            _mode = v.first;
            _recent.clear();
            _refresh();
          },
        ),
        const SizedBox(height: 14),
        _ResultCard(
          value: _value,
          onAgain: _again,
          onCopy: () => _copy(_value),
          onSave: _mode == _Mode.pin
              ? null
              : () => context.push<void>(
                  ItemFormPage(kind: ItemKind.login, password: _value),
                ),
        ),
        const SizedBox(height: 16),
        StrengthMeter(_value, bits: _bits),
        const SizedBox(height: 16),
        switch (_mode) {
          _Mode.password => PasswordControls(
            options: _options,
            onChanged: _apply,
          ),
          _Mode.passphrase => PassphraseControls(
            options: _phrase,
            onChanged: _applyPhrase,
          ),
          _Mode.pin => LabelledSlider(
            label: 'Digits',
            value: _pinLength,
            min: 4,
            max: 12,
            onChanged: (v) {
              _pinLength = v;
              _refresh();
            },
          ),
        },
        if (_recent.isNotEmpty) ...[
          const SectionHeader('Just before'),
          Card(
            child: Column(
              children: [
                for (final value in _recent)
                  ListTile(
                    title: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Copy earlier value',
                      onPressed: () => _copy(value),
                      icon: const Icon(Icons.copy_rounded, size: 20),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.value,
    required this.onAgain,
    required this.onCopy,
    required this.onSave,
  });

  final String value;
  final VoidCallback onAgain;
  final VoidCallback onCopy;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
    decoration: BoxDecoration(
      color: const Color(0xFF172554),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Center(child: GeneratedText(value)),
        ),
        const SizedBox(height: 12),
        IconButtonTheme(
          data: IconButtonThemeData(
            style: IconButton.styleFrom(foregroundColor: Colors.white),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'Generate again',
                onPressed: onAgain,
                icon: const Icon(Icons.autorenew_rounded),
              ),
              IconButton(
                tooltip: 'Copy password',
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded),
              ),
              if (onSave != null)
                IconButton(
                  tooltip: 'Save to vault',
                  onPressed: onSave,
                  icon: const Icon(Icons.add_moderator_outlined),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
