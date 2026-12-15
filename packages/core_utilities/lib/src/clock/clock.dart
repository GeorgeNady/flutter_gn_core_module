/// Injectable clock contract enabling deterministic time in unit tests.
abstract interface class Clock {
  DateTime now();

  DateTime nowUtc();

  int currentEpochMillis();
}
