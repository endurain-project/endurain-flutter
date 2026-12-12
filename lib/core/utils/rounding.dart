/// Rounds [value] to the nearest integer, and a tie to the even one, as the
/// Endurain server (Python's `round`) does.
int roundHalfToEven(double value) {
  final lower = value.floor();
  final fraction = value - lower;
  if (fraction < 0.5) {
    return lower;
  }
  if (fraction > 0.5) {
    return lower + 1;
  }
  return lower.isEven ? lower : lower + 1;
}
