import 'dart:math';
import '../config/app_config.dart';

/// Configurable exponential backoff policy with jitter and Retry-After support.
class RetryPolicy {
  RetryPolicy({
    this.maxAttempts = AppConfig.maxRetryAttempts,
    this.baseDelay = const Duration(seconds: AppConfig.retryBaseDelaySeconds),
    this.multiplier = AppConfig.retryBackoffMultiplier,
    this.maxDelay = const Duration(seconds: AppConfig.retryMaxDelaySeconds),
    this.jitterRatio = AppConfig.retryJitterRatio,
    double Function()? randomNextDouble,
  }) : _randomNextDouble = randomNextDouble ?? Random().nextDouble;

  final int maxAttempts;
  final Duration baseDelay;
  final double multiplier;
  final Duration maxDelay;
  final double jitterRatio;
  final double Function() _randomNextDouble;

  bool isExhausted(int retryCount) => retryCount >= maxAttempts;

  /// Computes the delay before the next attempt for 1-based [retryCount].
  Duration computeDelay(int retryCount, {Duration? retryAfter}) {
    final attempt = retryCount < 1 ? 1 : retryCount;
    final exponentialMs =
        baseDelay.inMilliseconds * pow(multiplier, attempt - 1);
    final cappedMs = min(exponentialMs, maxDelay.inMilliseconds.toDouble());

    // Apply symmetric jitter in [-jitterRatio, +jitterRatio]
    final rand = _randomNextDouble().clamp(0.0, 1.0);
    final jitterFactor = 1.0 + ((rand * 2.0) - 1.0) * jitterRatio;
    final jitteredMs = (cappedMs * jitterFactor)
        .round()
        .clamp(baseDelay.inMilliseconds, maxDelay.inMilliseconds);

    final computed = Duration(milliseconds: jitteredMs);
    if (retryAfter != null && retryAfter > Duration.zero) {
      return retryAfter > computed ? retryAfter : computed;
    }
    return computed;
  }
}
