import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';
import '../model/hero_item.dart';

class MotionPicker {
  MotionPicker({
    this.threshold = 14,
    this.minInterval = const Duration(seconds: 2),
    Random? random,
  }) : _random = random ?? Random();

  final double threshold;
  final Duration minInterval;
  final Random _random;

  StreamSubscription<UserAccelerometerEvent>? _subscription;
  DateTime? _lastTrigger;

  void start(
      List<HeroItem> Function() getCatalog,
      void Function(HeroItem) onShake,
      void Function(Object) onError,
      ) {
    _subscription?.cancel();
    try {
      _subscription = userAccelerometerEventStream().listen(
            (event) {
          final magnitude = sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
          if (magnitude < threshold) return;

          final now = DateTime.now();
          if (_lastTrigger != null && now.difference(_lastTrigger!) < minInterval) {
            return;
          }

          final catalog = getCatalog();
          if (catalog.isEmpty) return;

          _lastTrigger = now;
          onShake(catalog[_random.nextInt(catalog.length)]);
        },
        onError: onError,
        cancelOnError: true,
      );
    } catch (error) {
      onError(error);
    }
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
