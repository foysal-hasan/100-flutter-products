import 'package:invoicely/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'invoicely',
    seed: mockSeed,
  );
  runApp(InvoicelyApp(services: services));
}
