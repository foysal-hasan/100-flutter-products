import 'package:helpdesk/core/core.dart';

import '../domain/alerts.dart';
import '../domain/people.dart';
import '../domain/sla.dart';
import '../domain/ticket.dart';
import '../domain/ticket_view.dart';
import 'cubits/prefs_cubit.dart';

/// Everything a page needs, joined from the separate collections.
///
/// Use [Desk.watch] in `build` and [Desk.read] in callbacks.
class Desk {
  Desk._(
    this.tickets,
    this.customers,
    List<Agent> agents,
    this.policies,
    this.prefs,
    String? myName,
  ) : agents = [
        for (final a in agents)
          a.id == meId && myName != null
              ? Agent(
                  id: a.id,
                  name: myName,
                  team: a.team,
                  online: a.online,
                  capacity: a.capacity,
                )
              : a,
      ];

  factory Desk.watch(BuildContext context) => Desk._(
    context.watch<CollectionCubit<Ticket>>().items,
    context.watch<CollectionCubit<Customer>>().items,
    context.watch<CollectionCubit<Agent>>().items,
    context.watch<CollectionCubit<SlaPolicy>>().items,
    context.watch<PrefsCubit>().state,
    context.watch<AccountCubit>().state.user?.name,
  );

  factory Desk.read(BuildContext context) => Desk._(
    context.read<CollectionCubit<Ticket>>().items,
    context.read<CollectionCubit<Customer>>().items,
    context.read<CollectionCubit<Agent>>().items,
    context.read<CollectionCubit<SlaPolicy>>().items,
    context.read<PrefsCubit>().state,
    context.read<AccountCubit>().state.user?.name,
  );

  final List<Ticket> tickets;
  final List<Customer> customers;
  final List<Agent> agents;
  final List<SlaPolicy> policies;
  final DeskPrefs prefs;

  bool can(Permission permission) => prefs.role.can(permission);

  Agent? agent(String id) => agents.where((a) => a.id == id).firstOrNull;

  Customer? customer(String id) =>
      customers.where((c) => c.id == id).firstOrNull;

  String agentName(String id) =>
      id.isEmpty ? 'Unassigned' : agent(id)?.name ?? 'Former agent';

  String customerName(String id) => customer(id)?.name ?? 'Deleted customer';

  /// Name of an agent or customer, for audit lines and messages.
  String personName(String id) =>
      agent(id)?.name ?? customer(id)?.name ?? 'Someone';

  SlaStatus sla(Ticket t) =>
      SlaStatus(t, SlaPolicy.of(t.priority, policies), DateTime.now());

  List<DeskAlert> get alerts => deskAlerts(tickets, policies, DateTime.now());

  int get unseenAlerts =>
      alerts.where((a) => !prefs.seenAlerts.contains(a.id)).length;

  List<Ticket> view(TicketView view, {String query = ''}) => view.apply(
    tickets,
    policies,
    DateTime.now(),
    query: query,
    customerText: (id) {
      final c = customer(id);
      return c == null ? '' : '${c.name} ${c.company} ${c.email}';
    },
  );
}

extension DeskActions on BuildContext {
  /// Saves [next] and offers to restore [previous].
  void saveTickets(
    List<Ticket> next,
    String message, {
    List<Ticket> previous = const [],
  }) {
    final cubit = read<CollectionCubit<Ticket>>();
    for (final t in next) {
      cubit.update(t);
    }
    _undoable(
      message,
      previous.isEmpty ? null : () => previous.forEach(cubit.update),
    );
  }

  /// Deletes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    _undoable(message, () => cubit.add(item));
  }

  void _undoable(String message, VoidCallback? undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: undo == null
                ? null
                : SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );
}
