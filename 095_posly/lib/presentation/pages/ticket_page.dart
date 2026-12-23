import 'package:posly/core/core.dart';

import '../widgets/ticket_view.dart';

/// The current ticket on phones.
class TicketPage extends StatelessWidget {
  const TicketPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Ticket'),
      actions: const [TicketMenu(), SizedBox(width: 8)],
    ),
    body: const TicketView(isPage: true),
  );
}
