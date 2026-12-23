import 'dart:async';

import 'package:calcify/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/calculation.dart';
import '../../domain/expression.dart';
import '../../domain/sheet.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/sheet_editor.dart';

/// Editor of one sheet. Saves by itself shortly after each change.
class SheetPage extends StatefulWidget {
  const SheetPage({super.key, required this.id});

  final String id;

  @override
  State<SheetPage> createState() => _SheetPageState();
}

class _SheetPageState extends State<SheetPage> {
  late final CollectionCubit<Sheet> _sheets = context.read();
  late final _title = TextEditingController(
    text: _sheets.byId(widget.id)?.title,
  );
  late final _text = TextEditingController(text: _sheets.byId(widget.id)?.text);
  Timer? _saving;

  @override
  void dispose() {
    if (_saving?.isActive ?? false) {
      _saving!.cancel();
      _save();
    }
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 600), _save);
  }

  void _save() {
    final title = _title.text.trim();
    _sheets.update(
      Sheet(
        id: widget.id,
        title: title.isEmpty ? 'Untitled' : title,
        text: _text.text,
        updatedAt: DateTime.now(),
      ),
    );
  }

  void _insert(String token) {
    final selection = _text.selection;
    final at = selection.isValid ? selection.start : _text.text.length;
    final end = selection.isValid ? selection.end : at;
    _text.value = TextEditingValue(
      text: _text.text.replaceRange(at, end, token),
      selection: TextSelection.collapsed(offset: at + token.length),
    );
    _changed();
  }

  Future<void> _copy(List<SheetLine> lines) async {
    final source = _text.text.split('\n');
    final buffer = StringBuffer(_title.text)..writeln();
    for (final (i, line) in lines.indexed) {
      final value = line.value;
      buffer.writeln(
        value == null ? source[i] : '${source[i]} = ${formatResult(value)}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) context.toast('Sheet copied with its results');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final variables = context.watch<CollectionCubit<Variable>>().items;
    final lines = evaluateSheet(
      _text.text,
      degrees: settings.degrees,
      variables: variableMap(variables),
    );
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _title,
          onChanged: (_) => _changed(),
          style: context.text.titleLarge,
          decoration: const InputDecoration(
            hintText: 'Title',
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy sheet',
            onPressed: () => _copy(lines),
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'How sheets work',
            onPressed: () => context.sheet<void>((_) => const _SheetHelp()),
            icon: const Icon(Icons.help_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SheetEditor(
                controller: _text,
                lines: lines,
                style: settings.style,
                onChanged: (_) => _changed(),
              ),
            ),
            const Divider(),
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  for (final token in [
                    '+',
                    '-',
                    '×',
                    '÷',
                    '%',
                    '=',
                    '# ',
                    'total',
                    'prev',
                    for (final v in variables) v.name,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(token.trim()),
                        onPressed: () => _insert(token),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHelp extends StatelessWidget {
  const _SheetHelp();

  static const _rules = [
    ('# Materials', 'Starts a section'),
    ('Tiles: 14 × 32.5', 'A label before the sum'),
    ('rent = 1,200', 'Names a value for later lines'),
    ('total', 'Adds up the section so far'),
    ('prev + 10%', 'Uses the result above'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('How sheets work', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'Write one sum per line. Results appear on the right.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 12),
      for (final (example, meaning) in _rules)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(example),
          subtitle: Text(meaning),
          textColor: context.colors.onSurface,
        ),
    ],
  );
}
