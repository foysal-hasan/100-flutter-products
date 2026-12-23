import 'package:keysafe/core/core.dart';

import '../../domain/access_event.dart';
import '../../domain/item.dart';
import 'clipboard_cubit.dart';
import 'settings_cubit.dart';

/// Changes the vault and records every access in the activity log.
class VaultController {
  VaultController.of(BuildContext context)
    : _items = context.read(),
      _events = context.read(),
      _clipboard = context.read(),
      _settings = context.read();

  final CollectionCubit<VaultItem> _items;
  final CollectionCubit<AccessEvent> _events;
  final ClipboardCubit _clipboard;
  final SettingsCubit _settings;

  static const _maxEvents = 200;

  void create(VaultItem item) {
    _items.add(item);
    _log(AccessAction.created, item);
  }

  /// Saves an edited [item]; the log says whether its password changed.
  void save(VaultItem item) {
    final before = _items.byId(item.id);
    _items.update(item);
    _log(
      AccessAction.edited,
      item,
      before != null && before.password != item.password ? 'New password' : '',
    );
  }

  /// Bookkeeping such as stars and folders, which is not worth logging.
  void update(VaultItem item) => _items.update(item);

  void trash(VaultItem item) {
    _items.update(item.trashed(DateTime.now()));
    _log(AccessAction.trashed, item);
  }

  void restore(VaultItem item) {
    _items.update(item.restored());
    _log(AccessAction.restored, item);
  }

  void deleteForever(VaultItem item) {
    _items.remove(item.id);
    _log(AccessAction.deleted, item);
  }

  /// Removes items whose time in the trash is over.
  void purgeExpired() {
    final now = DateTime.now();
    for (final item in _items.items) {
      if (item.isInTrash && item.daysLeft(now) == 0) deleteForever(item);
    }
  }

  void import(List<VaultItem> items) {
    for (final item in items) {
      _items.add(item);
    }
    _events.add(
      AccessEvent(
        id: newId(),
        at: DateTime.now(),
        action: AccessAction.imported,
        title: '${items.length} logins',
      ),
    );
  }

  void deleteFolder(Folder folder, CollectionCubit<Folder> folders) {
    for (final item in _items.items) {
      if (item.folderId == folder.id) _items.update(item.inFolder(null));
    }
    folders.remove(folder.id);
  }

  void revealed(VaultItem item, String field) =>
      _log(AccessAction.revealed, item, field);

  Future<void> copy(VaultItem item, String text, String field) {
    _log(AccessAction.copied, item, field);
    return copyText(text);
  }

  Future<void> copyText(String text) =>
      _clipboard.copy(text, seconds: _settings.state.clipboardSeconds);

  void _log(AccessAction action, VaultItem item, [String detail = '']) {
    _events.add(
      AccessEvent(
        id: newId(),
        at: DateTime.now(),
        action: action,
        title: item.title,
        itemId: item.id,
        detail: detail,
      ),
    );
    if (_events.items.length > _maxEvents) {
      _events.remove(_events.items.last.id);
    }
  }
}
