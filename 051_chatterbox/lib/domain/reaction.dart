/// Reactions a message can receive; each person has at most one.
enum Reaction {
  love('Love'),
  like('Like'),
  laugh('Funny'),
  wow('Wow'),
  sad('Sad'),
  party('Celebrate');

  const Reaction(this.label);

  final String label;
}
