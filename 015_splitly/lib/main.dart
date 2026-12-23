import 'package:splitly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'splitly',
    seed: mockSeed,
  );
  runApp(SplitlyApp(services: services));
}
