import 'package:flutter/services.dart';

void playEndOfTimeBeep() {
  SystemSound.play(SystemSoundType.alert);
  HapticFeedback.heavyImpact();
}

void playWarningChime() {
  SystemSound.play(SystemSoundType.click);
  HapticFeedback.mediumImpact();
}
