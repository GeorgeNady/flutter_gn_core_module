extension CoreDurationX on Duration {
  String toMmSs() {
    final totalSeconds = inSeconds.abs();
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return isNegative ? '-$minutes:$seconds' : '$minutes:$seconds';
  }
}
