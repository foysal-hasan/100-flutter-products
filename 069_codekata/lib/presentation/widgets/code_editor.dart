import 'package:codekata/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/auto_indent.dart';
import '../cubits/settings_cubit.dart';
import 'code_block.dart';

/// Text controller that colours JavaScript while typing.
class CodeController extends TextEditingController {
  CodeController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => TextSpan(
    style: style,
    children: CodeTheme.span(text, 'JavaScript').children,
  );

  /// Replaces the selection and leaves the cursor [back] characters before the
  /// end of [insert].
  void insert(String insert, {int back = 0}) {
    final range = selection.isValid
        ? selection
        : TextSelection.collapsed(offset: text.length);
    value = TextEditingValue(
      text: text.replaceRange(range.start, range.end, insert),
      selection: TextSelection.collapsed(
        offset: range.start + insert.length - back,
      ),
    );
  }
}

class _IndentFormatter extends TextInputFormatter {
  const _IndentFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursor = newValue.selection.baseOffset;
    if (newValue.text.length != oldValue.text.length + 1 || cursor < 1) {
      return newValue;
    }
    final edit = switch (newValue.text[cursor - 1]) {
      '\n' => afterNewLine(newValue.text, cursor),
      '}' => afterClosingBrace(newValue.text, cursor),
      _ => null,
    };
    return edit == null
        ? newValue
        : TextEditingValue(
            text: edit.text,
            selection: TextSelection.collapsed(offset: edit.cursor),
          );
  }
}

/// Code field with line numbers and a row of keys that phone keyboards hide.
class CodeEditor extends StatelessWidget {
  const CodeEditor({
    super.key,
    required this.controller,
    this.errorLine,
    this.onChanged,
  });

  final CodeController controller;
  final int? errorLine;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DojoSettingsCubit>().state;
    final style = CodeTheme.style(settings.fontSize.toDouble());
    const padding = EdgeInsets.symmetric(vertical: 14);
    return Column(
      children: [
        Expanded(
          child: ColoredBox(
            color: CodeTheme.background,
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: padding,
                        child: ValueListenableBuilder(
                          valueListenable: controller,
                          builder: (context, value, _) => _Gutter(
                            lines: '\n'.allMatches(value.text).length + 1,
                            errorLine: errorLine,
                            style: style,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: (box.maxWidth - 44).clamp(0, 9999),
                            ),
                            child: IntrinsicWidth(
                              child: TextField(
                                controller: controller,
                                onChanged: (_) => onChanged?.call(),
                                maxLines: null,
                                style: style,
                                cursorColor: const Color(0xFF34D399),
                                autocorrect: false,
                                enableSuggestions: false,
                                keyboardType: TextInputType.multiline,
                                smartDashesType: SmartDashesType.disabled,
                                smartQuotesType: SmartQuotesType.disabled,
                                inputFormatters: [
                                  if (settings.autoIndent)
                                    const _IndentFormatter(),
                                ],
                                decoration: const InputDecoration(
                                  filled: false,
                                  isDense: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.fromLTRB(
                                    12,
                                    14,
                                    24,
                                    14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _KeyRow(controller: controller, onChanged: onChanged),
      ],
    );
  }
}

class _Gutter extends StatelessWidget {
  const _Gutter({
    required this.lines,
    required this.errorLine,
    required this.style,
  });

  final int lines;
  final int? errorLine;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 44,
      child: Text.rich(
        TextSpan(
          children: [
            for (var i = 1; i <= lines; i++)
              TextSpan(
                text: i == lines ? '$i' : '$i\n',
                style: TextStyle(
                  color: i == errorLine
                      ? const Color(0xFFFCA5A5)
                      : CodeTheme.gutter,
                  fontWeight: i == errorLine ? FontWeight.w700 : null,
                ),
              ),
          ],
        ),
        textAlign: TextAlign.right,
        style: style,
      ),
    ),
  );
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({required this.controller, this.onChanged});

  final CodeController controller;
  final VoidCallback? onChanged;

  /// Label, inserted text and how far the cursor steps back.
  static const _keys = [
    ('tab', indentUnit, 0),
    ('{ }', '{}', 1),
    ('( )', '()', 1),
    ('[ ]', '[]', 1),
    ('=>', '=> ', 0),
    ('=', ' = ', 0),
    ('===', ' === ', 0),
    (';', ';', 0),
    ("' '", "''", 1),
    ('` `', '``', 1),
    ('<', ' < ', 0),
    ('>', ' > ', 0),
    ('&&', ' && ', 0),
    ('||', ' || ', 0),
    ('!', '!', 0),
    ('+', ' + ', 0),
  ];

  @override
  Widget build(BuildContext context) => Container(
    height: 46,
    color: const Color(0xFF18222E),
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      children: [
        for (final (label, insert, back) in _keys)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Material(
              color: const Color(0xFF2A3746),
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () {
                  controller.insert(insert, back: back);
                  onChanged?.call();
                },
                child: Container(
                  constraints: const BoxConstraints(minWidth: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(label, style: CodeTheme.style(13)),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
