extension CoreNumX on num {
  bool isBetween(num min, num max, {bool inclusive = true}) =>
      inclusive ? (this >= min && this <= max) : (this > min && this < max);
}
