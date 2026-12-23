import 'package:stockroom/core/core.dart';

/// Settings row that opens a sheet with single-choice [values].
class ChoiceSetting<T> extends StatelessWidget {
  const ChoiceSetting({
    super.key,
    required this.icon,
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.detailOf,
  });

  final IconData icon;
  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final String Function(T value)? detailOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(labelOf(selected)),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.sheet<void>(
      (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: sheet.text.titleLarge),
          const SizedBox(height: 8),
          for (final value in values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(labelOf(value)),
              subtitle: detailOf == null ? null : Text(detailOf!(value)),
              trailing: value == selected
                  ? Icon(Icons.check_rounded, color: sheet.colors.primary)
                  : null,
              onTap: () {
                onSelected(value);
                sheet.pop<void>();
              },
            ),
        ],
      ),
    ),
  );
}

class LinkSetting extends StatelessWidget {
  const LinkSetting({
    super.key,
    required this.icon,
    required this.title,
    required this.page,
  });

  final IconData icon;
  final String title;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(page),
  );
}

extension UndoMessenger on BuildContext {
  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}
