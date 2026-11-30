import 'package:fieldops_mobile/core/sync/retry_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RetryPolicy', () {
    test('first retry uses base delay (2s) when jitter is neutral', () {
      final policy = RetryPolicy(randomNextDouble: () => 0.5);
      expect(policy.computeDelay(1), equals(const Duration(seconds: 2)));
    });

    test('exponentially increases delay across attempts', () {
      final policy = RetryPolicy(randomNextDouble: () => 0.5);
      expect(policy.computeDelay(1), equals(const Duration(seconds: 2)));
      expect(policy.computeDelay(2), equals(const Duration(seconds: 4)));
      expect(policy.computeDelay(3), equals(const Duration(seconds: 8)));
      expect(policy.computeDelay(4), equals(const Duration(seconds: 16)));
      expect(policy.computeDelay(5), equals(const Duration(seconds: 32)));
    });

    test('caps delay at maximumDelay (5 minutes)', () {
      final policy = RetryPolicy(randomNextDouble: () => 0.5);
      expect(policy.computeDelay(12), equals(const Duration(minutes: 5)));
    });

    test('jitter stays within [-20%, +20%] and [baseDelay, maxDelay]', () {
      final minPolicy = RetryPolicy(randomNextDouble: () => 0.0);
      final maxPolicy = RetryPolicy(randomNextDouble: () => 1.0);

      // Attempt 1 base is 2s -> clamped to >= baseDelay (2s) and <= 2.4s
      expect(minPolicy.computeDelay(1), equals(const Duration(seconds: 2)));
      expect(
        maxPolicy.computeDelay(1),
        equals(const Duration(milliseconds: 2400)),
      );

      // Attempt 3 base is 8s -> [6.4s, 9.6s]
      expect(
        minPolicy.computeDelay(3),
        equals(const Duration(milliseconds: 6400)),
      );
      expect(
        maxPolicy.computeDelay(3),
        equals(const Duration(milliseconds: 9600)),
      );
    });

    test('isExhausted enforces maxAttempts = 5', () {
      final policy = RetryPolicy();
      expect(policy.isExhausted(4), isFalse);
      expect(policy.isExhausted(5), isTrue);
      expect(policy.isExhausted(6), isTrue);
    });

    test('respects positive Retry-After when longer than computed delay', () {
      final policy = RetryPolicy(randomNextDouble: () => 0.5);
      expect(
        policy.computeDelay(1, retryAfter: const Duration(seconds: 45)),
        equals(const Duration(seconds: 45)),
      );
      expect(
        policy.computeDelay(3, retryAfter: const Duration(seconds: 2)),
        equals(const Duration(seconds: 8)),
      );
    });
  });
}
