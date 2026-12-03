import 'dart:math';

class CrackTimeEstimate {
  const CrackTimeEstimate({
    required this.unit,
    required this.value,
    required this.huge,
  });

  /// One of: seconds, minutes, hours, days, years.
  final String unit;
  final double value;
  final bool huge;
}

/// A deliberately simple, transparent estimate: 2^bits trials at the given
/// guess rate. The UI labels it as an estimate, not a guarantee.
CrackTimeEstimate estimateCrackTime(
  double bits, {
  double guessesPerSecond = 1000,
}) {
  final seconds = pow(2, bits).toDouble() / guessesPerSecond;
  const minute = 60.0;
  const hour = 60.0 * minute;
  const day = 24.0 * hour;
  const year = 365.2425 * day;

  if (seconds < 1) {
    return CrackTimeEstimate(unit: 'seconds', value: seconds, huge: false);
  }
  if (seconds < minute) {
    return CrackTimeEstimate(unit: 'seconds', value: seconds, huge: false);
  }
  if (seconds < hour) {
    return CrackTimeEstimate(
      unit: 'minutes',
      value: seconds / minute,
      huge: false,
    );
  }
  if (seconds < day) {
    return CrackTimeEstimate(unit: 'hours', value: seconds / hour, huge: false);
  }
  if (seconds < year) {
    return CrackTimeEstimate(unit: 'days', value: seconds / day, huge: false);
  }
  return CrackTimeEstimate(
    unit: 'years',
    value: seconds / year,
    huge: seconds / year >= 1e15,
  );
}
