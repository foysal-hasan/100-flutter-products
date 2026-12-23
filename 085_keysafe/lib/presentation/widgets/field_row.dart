import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/vault_controller.dart';

/// One field of an item with copy, and reveal when it is secret.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.item, required this.field});

  final VaultItem item;
  final FieldKey field;

  @override
  Widget build(BuildContext context) {
    final value = item.fields[field] ?? '';
    void copy() => VaultController.of(context).copy(item, value, field.label);
    if (field.isSecret) {
      return SecretRow(
        label: field.label,
        value: value,
        onReveal: () => VaultController.of(context).revealed(item, field.label),
        onCopy: copy,
      );
    }
    return _Row(
      label: field.label,
      value: value,
      actions: [_CopyButton(label: field.label, onCopy: copy)],
    );
  }
}

/// Hidden value with show and copy actions.
class SecretRow extends StatefulWidget {
  const SecretRow({
    super.key,
    required this.label,
    required this.value,
    required this.onReveal,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onReveal;
  final VoidCallback onCopy;

  @override
  State<SecretRow> createState() => _SecretRowState();
}

class _SecretRowState extends State<SecretRow> {
  bool _isVisible = false;

  void _toggle() {
    setState(() => _isVisible = !_isVisible);
    if (_isVisible) widget.onReveal();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.label.toLowerCase();
    return _Row(
      label: widget.label,
      value: _isVisible ? widget.value : '••••••••••',
      actions: [
        IconButton(
          tooltip: _isVisible ? 'Hide $name' : 'Show $name',
          onPressed: _toggle,
          icon: Icon(
            _isVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
        _CopyButton(label: widget.label, onCopy: widget.onCopy),
      ],
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.label, required this.onCopy});

  final String label;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Copy ${label.toLowerCase()}',
    onPressed: () {
      onCopy();
      context.toast(copiedMessage(context, label));
    },
    icon: const Icon(Icons.copy_rounded),
  );
}

/// Says when the clipboard will be cleared.
String copiedMessage(BuildContext context, String label) {
  final seconds = context.read<SettingsCubit>().state.clipboardSeconds;
  return seconds == 0
      ? '$label copied'
      : '$label copied, cleared in $seconds s';
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, required this.actions});

  final String label;
  final String value;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: context.text.titleMedium),
            ],
          ),
        ),
        ...actions,
      ],
    ),
  );
}
