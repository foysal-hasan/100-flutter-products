import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../cubits/ticket_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/drawer_sheets.dart';
import '../widgets/item_tile.dart';
import '../widgets/ticket_view.dart';
import 'drawer_page.dart';
import 'inbox_page.dart';
import 'open_tickets_page.dart';
import 'posly_settings_page.dart';
import 'ticket_page.dart';

/// Menu grid. Wide screens show the ticket beside it.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _search = TextEditingController();
  var _category = 'All';
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final open = context.watch<CollectionCubit<OpenTicket>>().items.length;
    final shopName = context.watch<PreferencesCubit>().state.shopName;
    return Scaffold(
      appBar: AppBar(
        title: Text(shopName, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Open tickets',
            onPressed: () => context.push<void>(const OpenTicketsPage()),
            icon: Badge.count(
              count: open,
              isLabelVisible: open > 0,
              child: const Icon(Icons.table_restaurant_outlined),
            ),
          ),
          const InboxButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PoslySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) {
          final isWide = box.maxWidth >= 640;
          final menu = _menu(context);
          if (!isWide) {
            return Column(
              children: [
                Expanded(child: menu),
                const _TicketBar(),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: menu),
              const VerticalDivider(width: 1),
              const SizedBox(width: 312, child: TicketView()),
            ],
          );
        },
      ),
    );
  }

  Widget _menu(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (context.openShift == null) const _DrawerClosed(),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: SearchField(
          controller: _search,
          hint: 'Find an item',
          onChanged: (q) => setState(() => _query = q.trim().toLowerCase()),
        ),
      ),
      ChoiceChips<String>(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        values: const ['All', ...itemCategories],
        selected: _category,
        onSelected: (c) => setState(() => _category = c),
      ),
      Expanded(
        child: CollectionView<Item>(
          empty: const EmptyState(
            icon: Icons.sell_outlined,
            title: 'No items to sell',
            message: 'Add the first one on the Items tab.',
          ),
          builder: (context, items) {
            final visible = items
                .where(
                  (i) =>
                      i.isActive &&
                      (_category == 'All' || i.category == _category) &&
                      i.name.toLowerCase().contains(_query),
                )
                .toList();
            if (visible.isEmpty) {
              return EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No item found',
                actionLabel: 'Show all',
                onAction: () {
                  _search.clear();
                  setState(() {
                    _query = '';
                    _category = 'All';
                  });
                },
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 130,
                mainAxisExtent: 112,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: visible.length + 1,
              itemBuilder: (_, i) => i == visible.length
                  ? const CustomAmountTile()
                  : ItemTile(visible[i]),
            );
          },
        ),
      ),
    ],
  );
}

class _DrawerClosed extends StatelessWidget {
  const _DrawerClosed();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Material(
      color: context.colors.tertiary.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InfoTile(
        leading: IconTile(
          Icons.lock_outline_rounded,
          color: context.colors.tertiary,
        ),
        title: 'The cash drawer is closed',
        subtitle: 'Open it to take payments',
        trailing: TextButton(
          onPressed: () => context.sheet<void>((_) => const OpenDrawerSheet()),
          child: const Text('Open'),
        ),
        onTap: () => context.push<void>(const DrawerPage()),
      ),
    ),
  );
}

class _TicketBar extends StatelessWidget {
  const _TicketBar();

  @override
  Widget build(BuildContext context) {
    final ticket = context.watch<TicketCubit>().state;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        onPressed: ticket.isEmpty
            ? null
            : () => context.push<void>(const TicketPage()),
        child: ticket.isEmpty
            ? const Text('Tap items to start a ticket')
            : Row(
                spacing: 10,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF065F46),
                    child: Text(
                      '${ticket.itemCount}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      ticket.name.isEmpty ? 'View ticket' : ticket.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    context.money(ticket.totalCents),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
