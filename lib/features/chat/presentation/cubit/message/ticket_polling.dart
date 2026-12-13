import 'dart:async';

/// One polling timer for a visible ticket screen.
///
/// A tick that is still running does not start another request.
class TicketPolling {
  TicketPolling({this.interval = const Duration(seconds: 15)});

  final Duration interval;
  Timer? _timer;
  bool _inFlight = false;
  Future<void> Function()? _onTick;

  bool get isActive => _timer != null;

  bool get isInFlight => _inFlight;

  void update({
    required bool enabled,
    required Future<void> Function() onTick,
  }) {
    _onTick = onTick;
    if (!enabled) {
      stop();
      return;
    }
    _timer ??= Timer.periodic(interval, (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    final onTick = _onTick;
    if (onTick == null || _inFlight || _timer == null) return;
    _inFlight = true;
    onTick().whenComplete(() => _inFlight = false);
  }
}
