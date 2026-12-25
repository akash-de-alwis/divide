import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// How often per second the screen is redrawn, in Hz.
typedef ScreenSpeed = ({int now, int highest});

/// Android's answer to which speed the screen has, kept up to date while the
/// app is open. Null until it is known. `ScreenSpeed.kt` asks for the highest.
final ValueListenable<ScreenSpeed?> screenSpeed = _ScreenSpeed();

class _ScreenSpeed extends ValueNotifier<ScreenSpeed?> {
  _ScreenSpeed() : super(null) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') _set(call.arguments);
    });
    _ask();
  }

  static const _channel = MethodChannel('com.akashdealwis.divide/screen');

  Future<void> _ask() async {
    try {
      _set(await _channel.invokeMethod<Object>('speed'));
    } on MissingPluginException {
      // Not on Android, such as in tests.
    }
  }

  void _set(Object? answer) {
    if (answer case {
      'now': final double now,
      'highest': final double highest,
    }) {
      value = (now: now.round(), highest: highest.round());
    }
  }
}
