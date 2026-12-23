import 'package:daybook/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'daybook',
    seed: mockSeed,
  );
  runApp(DaybookApp(services: services));
}
