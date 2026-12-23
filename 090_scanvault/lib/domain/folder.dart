import 'package:scanvault/core/core.dart';

class Folder extends Entity {
  const Folder({
    required this.id,
    required this.name,
    required this.colorValue,
    this.parentId,
  });

  @override
  final String id;
  final String name;
  final int colorValue;

  /// Null at the top level.
  final String? parentId;

  Folder copyWith({
    String? name,
    int? colorValue,
    String? Function()? parentId,
  }) => Folder(
    id: id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    parentId: parentId == null ? this.parentId : parentId(),
  );

  @override
  List<Object?> get props => [id, name, colorValue, parentId];
}

/// Read-only view of the folder hierarchy.
class FolderTree {
  FolderTree(Iterable<Folder> folders)
    : _byId = {for (final folder in folders) folder.id: folder};

  final Map<String, Folder> _byId;

  Folder? operator [](String? id) => _byId[id];

  /// Folders directly inside [parentId], by name. A folder whose parent was
  /// removed counts as top level.
  List<Folder> childrenOf(String? parentId) =>
      _byId.values
          .where(
            (f) =>
                f.parentId == parentId ||
                parentId == null && !_byId.containsKey(f.parentId),
          )
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  /// Top-level ancestor first, ending with the folder itself.
  List<Folder> pathOf(String? id) {
    final path = <Folder>[];
    for (
      var folder = _byId[id];
      folder != null && !path.contains(folder);
      folder = _byId[folder.parentId]
    ) {
      path.insert(0, folder);
    }
    return path;
  }

  /// [id] and everything below it.
  Set<String> subtreeOf(String id) {
    final found = {id};
    var hasGrown = true;
    while (hasGrown) {
      final before = found.length;
      found.addAll(
        _byId.values
            .where((f) => found.contains(f.parentId))
            .map((f) => f.id)
            .toList(),
      );
      hasGrown = found.length > before;
    }
    return found;
  }

  /// A folder may not move into itself or anything inside it.
  bool canMove(String id, String? target) =>
      target == null || !subtreeOf(id).contains(target);

  /// All folders in display order with their depth.
  List<(Folder, int)> flatten([String? parentId, int depth = 0]) => [
    for (final folder in childrenOf(parentId)) ...[
      (folder, depth),
      ...flatten(folder.id, depth + 1),
    ],
  ];

  /// Names are unique within a parent, ignoring case.
  bool isNameTaken(String name, String? parentId, {String? exceptId}) =>
      childrenOf(parentId).any(
        (f) =>
            f.id != exceptId &&
            f.name.toLowerCase() == name.trim().toLowerCase(),
      );
}
