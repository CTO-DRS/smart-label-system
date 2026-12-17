import 'dart:convert';
import 'dart:math';

import 'pairing.dart';

/// Bearer tokens handed out after a correct PIN. Kept in memory only: a
/// host restart or a new PIN signs every phone out.
class TokenStore {
  TokenStore({Random? random}) : _random = random ?? Random.secure();

  final Random _random;
  final _tokens = <String, String>{}; // token -> device name

  /// A new 32-byte url-safe token for [device].
  String issue(String device) {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final t = base64Url.encode(bytes).replaceAll('=', '');
    _tokens[t] = device;
    return t;
  }

  /// The device name for a valid token, else `null`. Compares every stored
  /// token in constant time.
  String? deviceFor(String? token) {
    if (token == null || token.isEmpty) return null;
    String? hit;
    for (final e in _tokens.entries) {
      if (constantTimeEquals(e.key, token)) hit = e.value;
    }
    return hit;
  }

  int get count => _tokens.length;

  void revokeAll() => _tokens.clear();
}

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
/// may not try again until the window passes.
class PinGuard {
  PinGuard({
    this.maxFailures = 5,
    this.window = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _failures = RateLimiter(max: maxFailures, window: window, clock: clock);

  final int maxFailures;
  final Duration window;
  final RateLimiter _failures;

  bool locked(String peer) => _failures.used(peer) >= maxFailures;

  /// Checks [given] against [pin]. A wrong PIN counts a failure; a right one
  /// clears the peer's count.
  bool check(String peer, String pin, String given) {
    if (locked(peer)) return false;
    if (isValidPin(given) && constantTimeEquals(pin, given)) {
      _failures.reset(peer);
      return true;
    }
    _failures.allow(peer);
    return false;
  }
}
