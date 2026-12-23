import 'package:mindbranch/core/core.dart' show Entity, newId;

import 'map_layout.dart';
import 'map_tree.dart';

const canvasSize = 3200.0;
const nodePalette = [
  0xFF9333EA,
  0xFFE11D48,
  0xFFC2410C,
  0xFF059669,
  0xFF2563EB,
  0xFF475569,
];

enum TaskStatus { none, open, done }

/// Icon shown on an idea.
enum Marker {
  none('None'),
  star('Key idea'),
  question('Question'),
  risk('Risk'),
  idea('Insight'),
  money('Cost'),
  people('People'),
  place('Place'),
  time('Timing');

  const Marker(this.label);

  final String label;
}

class MindNode extends Entity {
  const MindNode({
    required this.id,
    required this.text,
    required this.x,
    required this.y,
    required this.color,
    this.notes = '',
    this.marker = Marker.none,
    this.status = TaskStatus.none,
    this.due,
    this.linkedMapId = '',
    this.collapsed = false,
  });

  @override
  final String id;
  final String text;

  /// Centre on the canvas.
  final double x;
  final double y;
  final int color;
  final String notes;
  final Marker marker;
  final TaskStatus status;

  /// Day the task is due. Only meaningful for tasks.
  final DateTime? due;

  /// Another map opened from this idea.
  final String linkedMapId;

  /// Hides the branches below this idea.
  final bool collapsed;

  bool get isTask => status != TaskStatus.none;
  bool get isDone => status == TaskStatus.done;

  MindNode copyWith({
    String? id,
    String? text,
    double? x,
    double? y,
    int? color,
    String? notes,
    Marker? marker,
    TaskStatus? status,
    DateTime? Function()? due,
    String? linkedMapId,
    bool? collapsed,
  }) => MindNode(
    id: id ?? this.id,
    text: text ?? this.text,
    x: x ?? this.x,
    y: y ?? this.y,
    color: color ?? this.color,
    notes: notes ?? this.notes,
    marker: marker ?? this.marker,
    status: status ?? this.status,
    due: due == null ? this.due : due(),
    linkedMapId: linkedMapId ?? this.linkedMapId,
    collapsed: collapsed ?? this.collapsed,
  );

  @override
  List<Object?> get props => [
    id,
    text,
    x,
    y,
    color,
    notes,
    marker,
    status,
    due,
    linkedMapId,
    collapsed,
  ];
}

/// Connection between two nodes. The first link to a node makes it a branch;
/// any further link is a cross-reference.
typedef MindLink = ({String from, String to});

class MindMap extends Entity {
  const MindMap({
    required this.id,
    required this.title,
    required this.nodes,
    required this.links,
    required this.createdAt,
    required this.updatedAt,
    this.layout = MapLayout.compact,
    this.folderId = '',
    this.favourite = false,
    this.deletedAt,
  });

  /// A central idea with one branch for each of [branches].
  factory MindMap.withBranches(
    String title,
    List<String> branches, {
    MapLayout layout = MapLayout.compact,
  }) {
    MindNode node(String text, int color) =>
        MindNode(id: newId(), text: text, x: 0, y: 0, color: color);
    final root = node(title, nodePalette.first);
    final nodes = [
      for (final (i, text) in branches.indexed)
        node(text, nodePalette[1 + i % (nodePalette.length - 1)]),
    ];
    final now = DateTime.now();
    return arrange(
      MindMap(
        id: newId(),
        title: title,
        nodes: [root, ...nodes],
        links: [for (final n in nodes) (from: root.id, to: n.id)],
        layout: layout,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  @override
  final String id;
  final String title;

  /// The first node is the central idea.
  final List<MindNode> nodes;
  final List<MindLink> links;
  final DateTime createdAt;
  final DateTime updatedAt;
  final MapLayout layout;
  final String folderId;
  final bool favourite;

  /// Set while the map is in the trash.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  MindNode? node(String? id) => nodes.where((n) => n.id == id).firstOrNull;

  bool connected(String a, String b) => links.any((l) => _joins(l, a, b));

  static bool _joins(MindLink l, String a, String b) =>
      (l.from == a && l.to == b) || (l.from == b && l.to == a);

  /// Links the nodes, or removes the link if they are already connected. A
  /// loose idea becomes a branch of the idea it is linked to.
  MindMap toggleLink(String a, String b) {
    if (a == b) return this;
    if (connected(a, b)) {
      return copyWith(links: links.where((l) => !_joins(l, a, b)).toList());
    }
    final isLoose = a != nodes.first.id && MapTree(this).roots.contains(a);
    final link = isLoose ? (from: b, to: a) : (from: a, to: b);
    return copyWith(links: [...links, link]);
  }

  MindMap addNode(MindNode node, {String? parentId}) => copyWith(
    nodes: [...nodes, node],
    links: parentId == null ? links : [...links, (from: parentId, to: node.id)],
  );

  MindMap replaceNode(MindNode node) =>
      copyWith(nodes: [for (final n in nodes) n.id == node.id ? node : n]);

  MindMap removeNode(String id) => _removeAll({id});

  /// Removes the idea with every branch below it. The central idea stays.
  MindMap removeBranch(String id) => id == nodes.first.id
      ? this
      : _removeAll({id, ...MapTree(this).descendants(id)});

  MindMap _removeAll(Set<String> ids) => copyWith(
    nodes: nodes.where((n) => !ids.contains(n.id)).toList(),
    links: links
        .where((l) => !ids.contains(l.from) && !ids.contains(l.to))
        .toList(),
  );

  MindMap copyWith({
    String? id,
    String? title,
    List<MindNode>? nodes,
    List<MindLink>? links,
    DateTime? createdAt,
    DateTime? updatedAt,
    MapLayout? layout,
    String? folderId,
    bool? favourite,
    DateTime? Function()? deletedAt,
  }) => MindMap(
    id: id ?? this.id,
    title: title ?? this.title,
    nodes: nodes ?? this.nodes,
    links: links ?? this.links,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    layout: layout ?? this.layout,
    folderId: folderId ?? this.folderId,
    favourite: favourite ?? this.favourite,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
  );

  @override
  List<Object?> get props => [
    id,
    title,
    nodes,
    links,
    createdAt,
    updatedAt,
    layout,
    folderId,
    favourite,
    deletedAt,
  ];
}
