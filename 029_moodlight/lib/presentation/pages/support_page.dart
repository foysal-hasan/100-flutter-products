import 'package:flutter/services.dart';
import 'package:moodlight/core/core.dart';

import '../../domain/calm.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';

/// The user's own plan for hard days.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  Future<void> _copy(BuildContext context, SupportItem item) async {
    await Clipboard.setData(ClipboardData(text: item.detail));
    if (context.mounted) context.toast('${item.title}: ${item.detail} copied');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My support plan')),
    bottomNavigationBar: BottomAction(
      label: 'Add to my plan',
      icon: Icons.add_rounded,
      onPressed: () => context.sheet<void>((_) => const _SupportSheet()),
    ),
    body: CollectionView<SupportItem>(
      builder: (context, items) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          AppCard(
            color: Color.alphaBlend(
              context.colors.primary.withValues(alpha: 0.14),
              context.colors.surfaceContainerLow,
            ),
            child: Text(
              'If you might hurt yourself or someone else, call your local emergency number now. Moodlight is a journal and cannot help in a crisis.',
              style: context.text.bodyLarge,
            ),
          ),
          for (final kind in SupportKind.values) ...[
            SectionHeader(
              kind == SupportKind.person
                  ? 'People I can call'
                  : 'Things that help me',
            ),
            if (!items.any((i) => i.kind == kind))
              AppCard(
                child: Text(
                  kind == SupportKind.person
                      ? 'Add someone you trust while you feel well.'
                      : 'What has helped before? Write it down for later.',
                ),
              ),
            for (final item in items.where((i) => i.kind == kind))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoRow(
                  leading: kind == SupportKind.person
                      ? Avatar(item.title, size: 46)
                      : TintedIcon(
                          Icons.favorite_rounded,
                          color: context.colors.tertiary,
                        ),
                  title: item.title,
                  subtitle: item.detail.isEmpty ? 'No note' : item.detail,
                  trailing: kind == SupportKind.person && item.detail.isNotEmpty
                      ? IconButton(
                          tooltip: 'Copy number of ${item.title}',
                          onPressed: () => _copy(context, item),
                          icon: const Icon(Icons.copy_rounded, size: 20),
                        )
                      : null,
                  onTap: () =>
                      context.sheet<void>((_) => _SupportSheet(item: item)),
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

class _SupportSheet extends StatefulWidget {
  const _SupportSheet({this.item});

  final SupportItem? item;

  @override
  State<_SupportSheet> createState() => _SupportSheetState();
}

class _SupportSheetState extends State<_SupportSheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _detail = TextEditingController(text: widget.item?.detail);
  late SupportKind _kind = widget.item?.kind ?? SupportKind.person;

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final item = SupportItem(
      id: widget.item?.id ?? newId(),
      kind: _kind,
      title: _title.text.trim(),
      detail: _detail.text.trim(),
    );
    final cubit = context.read<CollectionCubit<SupportItem>>();
    context.pop<void>();
    await (widget.item == null ? cubit.add(item) : cubit.update(item));
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isPerson = _kind == SupportKind.person;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            item == null ? 'Add to my plan' : 'Edit',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 16),
          WrapChoice<SupportKind>(
            values: SupportKind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            onSelected: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _title,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: isPerson ? 'Name' : 'What helps?',
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _detail,
            keyboardType: isPerson ? TextInputType.phone : null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: isPerson ? 'Phone' : 'Note to myself',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('Save')),
          if (item != null)
            TextButton(
              onPressed: () => context
                ..removeWithUndo<SupportItem>(item, '${item.title} removed')
                ..pop<void>(),
              child: const Text('Remove'),
            ),
        ],
      ),
    );
  }
}
