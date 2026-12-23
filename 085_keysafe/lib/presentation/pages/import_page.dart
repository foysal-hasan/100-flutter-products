import 'package:keysafe/core/core.dart';

import '../../domain/csv.dart';
import '../../domain/item.dart';
import '../cubits/vault_controller.dart';
import '../widgets/vault_widgets.dart';

/// Imports pasted CSV after showing what it contains.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  static const _example =
      'name,url,username,password\n'
      'Mapleway,https://mapleway.example,alex@example.com,Demo-Pass-119\n'
      'Mailbird,https://mailbird.example,alex@example.com,Demo-Pass-120\n'
      'Drawio,http://drawio.example,alexdraws,"comma,quote""demo"\n'
      'Broken row,https://broken.example,alex,';

  final _text = TextEditingController();
  ImportPreview? _preview;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _read() {
    FocusScope.of(context).unfocus();
    try {
      final preview = readLogins(
        _text.text,
        existing: context.read<CollectionCubit<VaultItem>>().items,
        newId: newId,
        now: DateTime.now(),
      );
      setState(() {
        _preview = preview;
        _error = null;
      });
    } on FormatException catch (failure) {
      setState(() {
        _preview = null;
        _error = failure.message;
      });
    }
  }

  void _import(ImportPreview preview) {
    VaultController.of(context).import(preview.items);
    context
      ..pop<void>()
      ..toast('${preview.items.length} logins imported');
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return Scaffold(
      appBar: AppBar(title: const Text('Import logins')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const DemoNotice(),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            minLines: 5,
            maxLines: 9,
            autocorrect: false,
            keyboardType: TextInputType.multiline,
            onChanged: (_) {
              if (_preview != null) setState(() => _preview = null);
            },
            decoration: InputDecoration(
              labelText: 'CSV text',
              alignLabelWithHint: true,
              hintText: 'name,url,username,password',
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _text.text = _example;
                    _preview = null;
                    _error = null;
                  }),
                  child: const Text('Use example'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: _read,
                  child: const Text('Check'),
                ),
              ),
            ],
          ),
          if (preview != null) ...[
            SectionHeader('${preview.items.length} new logins'),
            if (preview.duplicates > 0)
              _Remark(
                Icons.content_copy_rounded,
                '${preview.duplicates} already in the vault, left out',
              ),
            if (preview.skipped > 0)
              _Remark(
                Icons.error_outline_rounded,
                '${preview.skipped} without a name or password, left out',
              ),
            if (preview.items.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final item in preview.items)
                      ListTile(
                        leading: IconBadge(
                          kindIcon(item.kind),
                          color: kindColor(item.kind),
                        ),
                        title: Text(item.title),
                        subtitle: Text(item.subtitle),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _import(preview),
                child: Text('Import ${preview.items.length}'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Remark extends StatelessWidget {
  const _Remark(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      spacing: 10,
      children: [
        Icon(icon, size: 18, color: context.colors.onSurfaceVariant),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
