import 'package:satoshi_view/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'satoshi_view',
    seed: mockSeed,
  );
  runApp(SatoshiViewApp(services: services));
}
