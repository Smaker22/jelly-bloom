/// The six jellies, lowest first. `level` is 1-6.
enum JellyType {
  baby('Baby Jelly'),
  bubble('Bubble Jelly'),
  mint('Mint Jelly'),
  peach('Peach Jelly'),
  crystal('Crystal Jelly'),
  rainbow('Rainbow Jelly');

  const JellyType(this.label);

  final String label;

  int get level => index + 1;

  /// Null for Rainbow, which has nothing above it.
  JellyType? get next =>
      index + 1 < JellyType.values.length ? JellyType.values[index + 1] : null;
}
