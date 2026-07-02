import 'package:flutter_test/flutter_test.dart';
import 'package:crypto_mining_tycoon/domain/usecases/mining_usecases.dart';

void main() {
  final calculate = CalculateMiningYield();

  test('basic machine yields the slow base rate over 1 hour', () {
    final result = calculate(
      machineType: 'basic',
      elapsed: const Duration(hours: 1),
    );
    expect(result, closeTo(0.0008 * 3600, 0.001));
  });

  test('premium machine yields ~15x the basic rate over the same duration', () {
    final basic = calculate(machineType: 'basic', elapsed: const Duration(minutes: 30));
    final premium = calculate(machineType: 'premium', elapsed: const Duration(minutes: 30));
    expect(premium / basic, closeTo(15, 0.01));
  });

  test('zero elapsed time yields zero credits', () {
    final result = calculate(machineType: 'basic', elapsed: Duration.zero);
    expect(result, 0.0);
  });
}
