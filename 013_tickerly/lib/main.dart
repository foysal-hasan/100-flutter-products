import 'package:tickerly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'tickerly',
    seed: mockSeed,
  );
  runApp(TickerlyApp(services: services));
}
