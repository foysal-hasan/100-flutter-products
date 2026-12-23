import 'package:nutrilog/core/core.dart';

import '../widgets/food_hub.dart';
import 'food_form_page.dart';
import 'recipe_form_page.dart';

class FoodsPage extends StatelessWidget {
  const FoodsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Foods'),
      actions: [
        PopupMenuButton<Widget>(
          tooltip: 'Create',
          icon: const Icon(Icons.add_rounded),
          onSelected: (page) => context.push<void>(page),
          itemBuilder: (_) => const [
            PopupMenuItem(value: FoodFormPage(), child: Text('New food')),
            PopupMenuItem(value: RecipeFormPage(), child: Text('New recipe')),
          ],
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: FoodHub(date: DateTime.now()),
  );
}
