import 'package:keysafe/core/core.dart';

import '../../domain/health.dart';
import '../../domain/item.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/vault_controller.dart';
import '../widgets/code_view.dart';
import '../widgets/field_row.dart';
import '../widgets/payment_card.dart';
import '../widgets/vault_widgets.dart';
import 'item_form_page.dart';

class ItemPage extends StatelessWidget {
  const ItemPage({super.key, required this.id});

  final String id;

  void _trash(BuildContext context, VaultItem item) {
    final controller = VaultController.of(context)..trash(item);
    context
      ..showUndo(
        '${item.title} moved to the trash',
        () => controller.restore(item),
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<VaultItem>>();
    final item = cubit.byId(id);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.key_off_rounded,
          title: 'Item deleted',
        ),
      );
    }
    final controller = VaultController.of(context);
    final otp = item.fields[FieldKey.otpSecret];
    final folder = item.folderId == null
        ? null
        : context.watch<CollectionCubit<Folder>>().byId(item.folderId!);
    final maxAge = context.select((SettingsCubit c) => c.state.maxAgeDays);
    final issues = HealthReport.of(
      cubit.items,
      now: DateTime.now(),
      maxAgeDays: maxAge,
    ).of(item);
    final shown = item.kind.fields.where(
      (f) => item.fields.containsKey(f) && f != FieldKey.otpSecret,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: item.isInTrash
            ? null
            : [
                IconButton(
                  tooltip: item.isFavourite
                      ? 'Remove from favourites'
                      : 'Add to favourites',
                  onPressed: () => controller.update(
                    item.copyWith(isFavourite: !item.isFavourite),
                  ),
                  icon: Icon(
                    item.isFavourite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: item.isFavourite ? const Color(0xFFF5A524) : null,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () => context.push<void>(
                    ItemFormPage(kind: item.kind, item: item),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Move to trash',
                  onPressed: () => _trash(context, item),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (item.isInTrash) ...[
            _TrashBanner(item: item),
            const SizedBox(height: 14),
          ],
          if (item.kind == ItemKind.card) ...[
            PaymentCard(item: item),
            const SizedBox(height: 14),
          ],
          if (issues.isNotEmpty && !item.isInTrash) ...[
            _IssueCard(item: item, issues: issues),
            const SizedBox(height: 14),
          ],
          Card(
            child: Column(
              children: [
                for (final (i, field) in shown.indexed) ...[
                  if (i > 0) const Divider(indent: 16),
                  FieldRow(item: item, field: field),
                ],
              ],
            ),
          ),
          if (item.password.isNotEmpty) ...[
            const SizedBox(height: 16),
            StrengthMeter(item.password),
          ],
          if (otp != null) ...[
            const SectionHeader('One-time code'),
            CodeView(item: item, secret: otp),
          ],
          if (item.history.isNotEmpty) _History(item: item),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(item.kind.label, icon: kindIcon(item.kind)),
              if (folder != null)
                Pill(
                  folder.name,
                  icon: Icons.folder_rounded,
                  color: toneOf(context, folderColors[folder.color]),
                ),
              Pill(
                'Changed ${Fmt.date(item.updatedAt)}',
                icon: Icons.edit_calendar_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IssueCard extends StatelessWidget {
  const _IssueCard({required this.item, required this.issues});

  final VaultItem item;
  final List<IssueKind> issues;

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(context, const Color(0xFFB45309));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final issue in issues)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, right: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(issueIcon(issue), color: tone, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${issue.label}. ${issue.advice}',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                final controller = VaultController.of(context)
                  ..update(item.copyWith(isIgnored: true));
                context.showUndo(
                  'Left out of the health report',
                  () => controller.update(item),
                );
              },
              child: const Text('Ignore this item'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrashBanner extends StatelessWidget {
  const _TrashBanner({required this.item});

  final VaultItem item;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        const Icon(Icons.delete_outline_rounded),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'In the trash. Deleted for good in '
            '${item.daysLeft(DateTime.now())} days.',
          ),
        ),
        TextButton(
          onPressed: () => VaultController.of(context).restore(item),
          child: const Text('Restore'),
        ),
      ],
    ),
  );
}

/// Earlier passwords, which help when a site did not accept the new one.
class _History extends StatelessWidget {
  const _History({required this.item});

  final VaultItem item;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionHeader('Earlier passwords'),
      Card(
        child: Column(
          children: [
            for (final past in item.history)
              SecretRow(
                label: 'Until ${Fmt.date(past.replacedAt)}',
                value: past.value,
                onReveal: () => VaultController.of(
                  context,
                ).revealed(item, 'Earlier password'),
                onCopy: () => VaultController.of(
                  context,
                ).copy(item, past.value, 'Earlier password'),
              ),
          ],
        ),
      ),
    ],
  );
}
