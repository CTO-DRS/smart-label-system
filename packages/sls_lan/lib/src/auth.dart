import 'pairing.dart';

/// Sliding-window limiter per peer address.
class RateLimiter {
  RateLimiter({required this.max, required this.window, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final int max;
  final Duration window;
  final DateTime Function() _clock;
  final _hits = <String, List<DateTime>>{};

  /// Records a hit; false when [peer] has used up its [max] in [window].
  bool allow(String peer) {
    final now = _clock();
    final list = _hits.putIfAbsent(peer, () => <DateTime>[]);
    list.removeWhere((t) => now.difference(t) >= window);
    if (list.length >= max) return false;
    list.add(now);
    return true;
  }

  /// Hits still inside the window, without recording one.
  int used(String peer) {
    final now = _clock();
    return (_hits[peer] ?? const []).where((t) => now.difference(t) < window).length;
  }

  void reset(String peer) => _hits.remove(peer);
}

/// Wrong-PIN lockout: after [maxFailures] wrong PINs in [window], the peer
/// may not try again until the window passes. Peers can change address on
/// a LAN, so [maxGlobalFailures] wrong PINs from anyone within
/// [globalWindow] stop all pairing until that window passes (a 6-digit PIN
/// then takes years to guess: 20 tries per 10 minutes).
class PinGuard {
  PinGuard({
    this.maxFailures = 5,
    this.window = const Duration(minutes: 5),
    this.maxGlobalFailures = 20,
    this.globalWindow = const Duration(minutes: 10),
    DateTime Function()? clock,
  }) : _failures = RateLimiter(max: maxFailures, window: window, clock: clock),
       _global = RateLimiter(max: maxGlobalFailures, window: globalWindow, clock: clock);

  final int maxFailures, maxGlobalFailures;
  final Duration window, globalWindow;
  final RateLimiter _failures, _global;

  bool get globallyLocked => _global.used('*') >= maxGlobalFailures;
  bool locked(String peer) => globallyLocked || _failures.used(peer) >= maxFailures;

  /// Checks [given] against [pin]. A wrong PIN counts a failure; a right one
  /// clears the peer's count.
  bool check(String peer, String pin, String given) {
    if (locked(peer)) return false;
    if (isValidPin(given) && constantTimeEquals(pin, given)) {
      _failures.reset(peer);
      return true;
    }
    _failures.allow(peer);
    _global.allow('*');
    return false;
  }
}
