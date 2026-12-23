import 'package:staffly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'staffly',
    seed: mockSeed,
  );
  runApp(StafflyApp(services: services));
}
