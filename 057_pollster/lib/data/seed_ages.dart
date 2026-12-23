/// Spreads [votes] over the age bands, leaning differently per [lean].
List<int> votesByAge(int votes, int lean) {
  const weights = [0.38, 0.29, 0.2, 0.13];
  final bands = [
    for (var i = 0; i < 4; i++) (votes * weights[(i + lean) % 4]).floor(),
  ];
  bands[lean % 4] += votes - bands.fold(0, (sum, n) => sum + n);
  return bands;
}
