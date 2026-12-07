import 'package:web/web.dart' as web;

web.AudioContext? _audioCtx;

web.AudioContext? _getAudioContext() {
  try {
    _audioCtx ??= web.AudioContext();
    if (_audioCtx!.state == 'suspended') {
      _audioCtx!.resume();
    }
    return _audioCtx;
  } catch (_) {
    return null;
  }
}

void playEndOfTimeBeep() {
  final ctx = _getAudioContext();
  if (ctx == null) return;

  try {
    final now = ctx.currentTime;
    const pulses = [
      (start: 0.0, duration: 0.16, freq: 880.0),
      (start: 0.22, duration: 0.16, freq: 880.0),
      (start: 0.44, duration: 0.34, freq: 1046.5),
    ];

    for (final p in pulses) {
      final osc = ctx.createOscillator();
      final gain = ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(p.freq, now + p.start);

      gain.gain.setValueAtTime(0.001, now + p.start);
      gain.gain.exponentialRampToValueAtTime(0.22, now + p.start + 0.02);
      gain.gain.exponentialRampToValueAtTime(0.001, now + p.start + p.duration);

      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(now + p.start);
      osc.stop(now + p.start + p.duration + 0.02);
    }
  } catch (_) {
    // Ignore autoplay restrictions
  }
}

void playWarningChime() {
  final ctx = _getAudioContext();
  if (ctx == null) return;

  try {
    final now = ctx.currentTime;
    final osc = ctx.createOscillator();
    final gain = ctx.createGain();
    osc.type = 'triangle';
    osc.frequency.setValueAtTime(660.0, now);

    gain.gain.setValueAtTime(0.001, now);
    gain.gain.exponentialRampToValueAtTime(0.12, now + 0.02);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.18);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + 0.2);
  } catch (_) {
    // Ignore audio errors
  }
}
