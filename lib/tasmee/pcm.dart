import 'dart:typed_data';

/// Recorder output (16 kHz mono, 16-bit little-endian PCM) as the floats the
/// recognizer takes, in [-1, 1) (PLAN 11.5). Pure; tested.
Float32List pcm16ToFloat32(Uint8List bytes) {
  final n = bytes.length ~/ 2;
  final out = Float32List(n);
  final view = ByteData.sublistView(bytes);
  for (var i = 0; i < n; i++) {
    out[i] = view.getInt16(i * 2, Endian.little) / 32768.0;
  }
  return out;
}

/// Peak level 0–1 of a block of PCM bytes, for the live meter.
double pcm16Peak(Uint8List bytes) {
  final view = ByteData.sublistView(bytes);
  var peak = 0;
  for (var i = 0; i + 1 < bytes.length; i += 2) {
    final v = view.getInt16(i, Endian.little).abs();
    if (v > peak) peak = v;
  }
  return (peak / 32768.0).clamp(0.0, 1.0);
}
