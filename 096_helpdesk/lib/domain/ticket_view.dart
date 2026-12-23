import 'package:helpdesk/core/core.dart';

import 'people.dart';
import 'sla.dart';
import 'ticket.dart';

enum TicketSort {
  deadline('Closest deadline'),
  newest('Newest first'),
  updated('Recently updated'),
  priority('Highest priority');

  const TicketSort(this.label);

  final String label;
}

/// A named filter and sort order over the queue.
class TicketView extends Entity {
  const TicketView({
    required this.id,
    required this.name,
    this.statuses = const {TicketStatus.open, TicketStatus.pending},
    this.priorities = const {},
    this.topics = const {},
    this.assigneeId,
    this.slaStates = const {},
    this.sort = TicketSort.deadline,
  });

  static const builtIn = [
    TicketView(id: 'all', name: 'All active'),
    TicketView(id: 'mine', name: 'Mine', assigneeId: meId),
    TicketView(id: 'free', name: 'Unassigned', assigneeId: ''),
    TicketView(
      id: 'risk',
      name: 'SLA risk',
      slaStates: {SlaState.atRisk, SlaState.breached},
    ),
    TicketView(
      id: 'solved',
      name: 'Solved',
      statuses: {TicketStatus.solved},
      sort: TicketSort.updated,
    ),
  ];

  @override
  final String id;
  final String name;

  /// Empty sets accept every value.
  final Set<TicketStatus> statuses;
  final Set<Priority> priorities;
  final Set<Topic> topics;
  final Set<SlaState> slaStates;

  /// Null accepts anyone; empty means unassigned.
  final String? assigneeId;
  final TicketSort sort;

  bool get isBuiltIn => builtIn.any((v) => v.id == id);

  int get ruleCount => [
    statuses.isNotEmpty,
    priorities.isNotEmpty,
    topics.isNotEmpty,
    slaStates.isNotEmpty,
    assigneeId != null,
  ].where((active) => active).length;

  /// Tickets matching this view and [query], in [sort] order. Merged tickets
  /// appear only when searching.
  List<Ticket> apply(
    List<Ticket> tickets,
    List<SlaPolicy> policies,
    DateTime now, {
    String query = '',
    String Function(String customerId)? customerText,
  }) {
    final words = query.trim().toLowerCase().replaceAll('#', '');
    final sla = {
      for (final t in tickets)
        t.id: SlaStatus(t, SlaPolicy.of(t.priority, policies), now),
    };
    bool accepts<T>(Set<T> set, T value) => set.isEmpty || set.contains(value);
    return tickets
        .where(
          (t) =>
              accepts(statuses, t.status) &&
              accepts(priorities, t.priority) &&
              accepts(topics, t.topic) &&
              accepts(slaStates, sla[t.id]!.state) &&
              (assigneeId == null || t.assigneeId == assigneeId) &&
              (words.isNotEmpty || !t.isMerged) &&
              [
                t.id,
                t.subject,
                ...t.tags,
                customerText?.call(t.customerId) ?? '',
              ].join(' ').toLowerCase().contains(words),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          TicketSort.deadline => sla[a.id]!.left.compareTo(sla[b.id]!.left),
          TicketSort.newest => b.createdAt.compareTo(a.createdAt),
          TicketSort.updated => b.updatedAt.compareTo(a.updatedAt),
          TicketSort.priority => a.priority.index.compareTo(b.priority.index),
        },
      );
  }

  TicketView copyWith({
    String? id,
    String? name,
    Set<TicketStatus>? statuses,
    Set<Priority>? priorities,
    Set<Topic>? topics,
    Set<SlaState>? slaStates,
    String? Function()? assigneeId,
    TicketSort? sort,
  }) => TicketView(
    id: id ?? this.id,
    name: name ?? this.name,
    statuses: statuses ?? this.statuses,
    priorities: priorities ?? this.priorities,
    topics: topics ?? this.topics,
    slaStates: slaStates ?? this.slaStates,
    assigneeId: assigneeId == null ? this.assigneeId : assigneeId(),
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    statuses,
    priorities,
    topics,
    slaStates,
    assigneeId,
    sort,
  ];
}
