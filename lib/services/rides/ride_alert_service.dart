import 'package:flutter/services.dart';

/// Sound + vibration for incoming ride requests.
/// Respects OS silent/DND where the platform allows.
class RideAlertService {
  bool _active = false;

  Future<void> startIncomingAlert() async {
    if (_active) return;
    _active = true;
    try {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {
      // Device may block haptics/sound in silent modes.
    }
  }

  Future<void> pulse() async {
    if (!_active) return;
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  Future<void> stop() async {
    _active = false;
  }
}
