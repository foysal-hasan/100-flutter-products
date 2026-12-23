import 'package:budgetbee/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'budgetbee',
    seed: mockSeed,
  );
  runApp(BudgetBeeApp(services: services));
}
