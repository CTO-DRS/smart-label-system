import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// One expiry notice ready to show (text already localized).
typedef ExpiryAlert = ({int id, String title, String body});

/// Shows expiry notices as system notifications.
///
/// Android only (flutter_local_notifications 19.4.2, BSD-3-Clause). On
/// Windows and elsewhere [supported] is false and the app shows the same
/// notices in its own list (expiry page), so the Windows plugin is never
/// initialised. There is no background scheduling: notices are raised only
/// when the app runs its check (at launch and «افحص الآن»).
abstract class ExpiryAlerts {
  bool get supported;

  /// Android 13+: asks for POST_NOTIFICATIONS at run time; true when allowed.
  Future<bool> ensurePermission();

  Future<void> show(List<ExpiryAlert> alerts);
}

/// In-app only (Windows, tests).
class InAppExpiryAlerts implements ExpiryAlerts {
  const InAppExpiryAlerts();
  @override
  bool get supported => false;
  @override
  Future<bool> ensurePermission() async => false;
  @override
  Future<void> show(List<ExpiryAlert> alerts) async {}
}

class AndroidExpiryAlerts implements ExpiryAlerts {
  AndroidExpiryAlerts({this.channelName = 'Expiry', this.channelDescription = ''});
  final String channelName, channelDescription;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = 'sls_expiry';

  @override
  bool get supported => true;

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> ensurePermission() async {
    await _init();
    final a = _android;
    if (a == null) return false;
    if (await a.areNotificationsEnabled() ?? false) return true;
    return await a.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> show(List<ExpiryAlert> alerts) async {
    await _init();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channel,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    for (final a in alerts) {
      await _plugin.show(a.id, a.title, a.body, details);
    }
  }
}

/// The platform's implementation: system notifications on Android only.
/// The channel name shows in Android's app notification settings.
ExpiryAlerts platformExpiryAlerts({
  String channelName = 'تنبيهات تاريخ الانتهاء',
  String description = '',
}) => Platform.isAndroid
    ? AndroidExpiryAlerts(channelName: channelName, channelDescription: description)
    : const InAppExpiryAlerts();
