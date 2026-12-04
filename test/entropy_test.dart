import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/shared/utils/entropy.dart';

void main() {
  test('very low entropy is measured in seconds', () {
    final result = estimateCrackTime(0);
    expect(result.unit, 'seconds');
    expect(result.value, lessThan(1));
  });

  test('medium entropy is measured in years', () {
    final result = estimateCrackTime(60);
    expect(result.unit, 'years');
    expect(result.value, greaterThan(0));
  });

  test('high entropy is measured in years and is astronomically large', () {
    final result = estimateCrackTime(120);
    expect(result.unit, 'years');
    expect(result.value, greaterThan(1e15));
  });
}
