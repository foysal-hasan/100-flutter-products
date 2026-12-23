import 'package:keysafe/core/core.dart';

enum AccessAction {
  created('Created'),
  edited('Edited'),
  revealed('Shown'),
  copied('Copied'),
  trashed('Moved to trash'),
  restored('Restored'),
  deleted('Deleted for good'),
  imported('Imported');

  const AccessAction(this.label);

  final String label;

  bool get isChange => this != revealed && this != copied;
}

/// One line of the vault's activity log. Holds names only, never secrets.
class AccessEvent extends Entity {
  const AccessEvent({
    required this.id,
    required this.at,
    required this.action,
    required this.title,
    this.itemId,
    this.detail = '',
  });

  @override
  final String id;
  final DateTime at;
  final AccessAction action;
  final String title;
  final String? itemId;

  /// For example which field was copied.
  final String detail;

  @override
  List<Object?> get props => [id, at, action, title, itemId, detail];
}
