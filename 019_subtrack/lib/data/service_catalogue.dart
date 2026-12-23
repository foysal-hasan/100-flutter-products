import '../domain/subscription.dart';

/// Known services that prefill the subscription form.
typedef ServiceTemplate = ({
  String name,
  SubscriptionCategory category,
  double price,
  BillingCycle cycle,
  double? yearlyPrice,
  int noticeDays,
});

ServiceTemplate _service(
  String name,
  SubscriptionCategory category,
  double price, {
  BillingCycle cycle = BillingCycle.monthly,
  double? yearly,
  int notice = 0,
}) => (
  name: name,
  category: category,
  price: price,
  cycle: cycle,
  yearlyPrice: yearly,
  noticeDays: notice,
);

final serviceCatalogue = <ServiceTemplate>[
  _service('Streamly', SubscriptionCategory.video, 15.99, yearly: 159),
  _service('Reelhouse', SubscriptionCategory.video, 8.99),
  _service('Kinoclub', SubscriptionCategory.video, 12.50, yearly: 125),
  _service('Animora', SubscriptionCategory.video, 7.99, yearly: 79),
  _service('Tunebox', SubscriptionCategory.music, 10.99, yearly: 109),
  _service('Podgarden', SubscriptionCategory.music, 4.99),
  _service('Vinylverse', SubscriptionCategory.music, 9.49),
  _service('Pixelboard Pro', SubscriptionCategory.work, 14.99, yearly: 144),
  _service('Notewise', SubscriptionCategory.work, 6, yearly: 60),
  _service('Draftly', SubscriptionCategory.work, 11, yearly: 99),
  _service('Mindframe AI', SubscriptionCategory.work, 20),
  _service('Liftlab Gym', SubscriptionCategory.fitness, 39, notice: 30),
  _service('Calmspace', SubscriptionCategory.fitness, 7.99, yearly: 59.99),
  _service('Stridemate', SubscriptionCategory.fitness, 5.99, yearly: 49),
  _service(
    'The Daily Ledger',
    SubscriptionCategory.news,
    24,
    cycle: BillingCycle.quarterly,
    notice: 14,
  ),
  _service('Longread', SubscriptionCategory.news, 5, yearly: 50),
  _service('Cloudnest 2 TB', SubscriptionCategory.cloud, 9.99, yearly: 99),
  _service('Vaultkey', SubscriptionCategory.cloud, 3.50, yearly: 36),
  _service('Playloft', SubscriptionCategory.games, 13.99, yearly: 119),
  _service('Quest Pass', SubscriptionCategory.games, 6.99),
  _service(
    'Greenbox Recipes',
    SubscriptionCategory.food,
    24,
    cycle: BillingCycle.weekly,
    notice: 5,
  ),
  _service('Beanpost Coffee', SubscriptionCategory.food, 18),
];
