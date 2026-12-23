import 'dart:async';

import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../../domain/one_time_code.dart';
import '../cubits/vault_controller.dart';
import 'field_row.dart';
import 'vault_widgets.dart';

/// Current one-time code with a countdown. Tapping copies it.
class CodeView extends StatefulWidget {
  const CodeView({
    super.key,
    required this.item,
    required this.secret,
    this.showsTitle = false,
  });

  final VaultItem item;

  /// Base32 setup key.
  final String secret;
  final bool showsTitle;

  @override
  State<CodeView> createState() => _CodeViewState();
}

class _CodeViewState extends State<CodeView> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final code = oneTimeCode(widget.secret, now);
    final left = secondsLeft(now);
    final tone = toneOf(
      context,
      left <= 5 ? const Color(0xFFDC2626) : context.colors.primary,
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: () {
        VaultController.of(context).copy(widget.item, code, 'One-time code');
        context.toast(copiedMessage(context, 'Code'));
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showsTitle)
                  Text(
                    '${widget.item.title}, ${widget.item.subtitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                Text(
                  '${code.substring(0, 3)} ${code.substring(3)}',
                  style: context.text.headlineMedium?.copyWith(
                    color: tone,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          SizedBox.square(
            dimension: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 38,
                  child: CircularProgressIndicator(
                    value: left / codePeriod,
                    strokeWidth: 4,
                    color: tone,
                    backgroundColor: context.colors.outlineVariant,
                  ),
                ),
                Text('$left', style: context.text.labelMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
