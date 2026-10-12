import 'dart:math' as math;
import 'dart:typed_data';

/// The 80-bin log-mel front end the recitation model was trained with (PLAN
/// 11.4 option 2). It reproduces the NeMo `AudioToMelSpectrogramPreprocessor`
/// settings in `model_config.yaml` as used by the Python reference
/// (`tools/asr_eval/bench_eval.py`, librosa): pre-emphasis 0.97, 25 ms
/// periodic Hann window, 10 ms hop, n_fft 512, Slaney mel scale 0–8 kHz, power
/// spectrum, natural log with floor 2^-24, then per-feature normalization over
/// time. Pure; checked against golden features (test/tasmee).
abstract final class LogMel {
  static const sampleRate = 16000;
  static const nFft = 512;
  static const winLength = 400;
  static const hop = 160;
  static const nMels = 80;
  static const nBins = nFft ~/ 2 + 1;
  static const _preemph = 0.97;
  static final _logGuard = math.pow(2, -24).toDouble();

  static final Float64List _window = _makeWindow();
  static final List<Float64List> _mel = _makeMelBank();
  static final Float64List _cos = _twiddles(math.cos);
  static final Float64List _sin = _twiddles((a) => -math.sin(a));

  /// Features as `[nMels][frames]`, row per mel bin. Empty for no audio.
  static List<Float64List> features(Float32List samples) {
    final n = samples.length;
    final frames = n ~/ hop + 1; // librosa: 1 + n // hop with centred frames
    if (n == 0) return [];
    // Pre-emphasis, in double precision.
    final x = Float64List(n);
    x[0] = samples[0];
    for (var i = 1; i < n; i++) {
      x[i] = samples[i] - _preemph * samples[i - 1];
    }
    // Centred frames: zero padding of nFft ~/ 2 on both sides.
    final pad = nFft ~/ 2;
    final re = Float64List(nFft);
    final im = Float64List(nFft);
    final power = Float64List(nBins);
    final out = List.generate(nMels, (_) => Float64List(frames));
    for (var t = 0; t < frames; t++) {
      final start = t * hop - pad;
      for (var k = 0; k < nFft; k++) {
        final idx = start + k;
        final s = (idx >= 0 && idx < n) ? x[idx] : 0.0;
        re[k] = s * _window[k];
        im[k] = 0;
      }
      _fft(re, im);
      for (var b = 0; b < nBins; b++) {
        power[b] = re[b] * re[b] + im[b] * im[b];
      }
      for (var m = 0; m < nMels; m++) {
        final weights = _mel[m];
        var acc = 0.0;
        for (var b = 0; b < nBins; b++) {
          acc += weights[b] * power[b];
        }
        out[m][t] = math.log(acc + _logGuard);
      }
    }
    // Per-feature normalization over time (population std, as the reference).
    for (final row in out) {
      var mean = 0.0;
      for (final v in row) {
        mean += v;
      }
      mean /= frames;
      var variance = 0.0;
      for (final v in row) {
        variance += (v - mean) * (v - mean);
      }
      final std = math.sqrt(variance / frames);
      for (var i = 0; i < frames; i++) {
        row[i] = (row[i] - mean) / (std + 1e-5);
      }
    }
    return out;
  }

  static Float64List _makeWindow() {
    // Periodic Hann of winLength, zero-padded to nFft (centred).
    final w = Float64List(nFft);
    final offset = (nFft - winLength) ~/ 2;
    for (var i = 0; i < winLength; i++) {
      w[offset + i] = 0.5 - 0.5 * math.cos(2 * math.pi * i / winLength);
    }
    return w;
  }

  /// Twiddle factors e^{-2πik/nFft} for k < nFft/2, from [f] of the angle.
  static Float64List _twiddles(double Function(double) f) {
    final t = Float64List(nFft ~/ 2);
    for (var k = 0; k < nFft ~/ 2; k++) {
      t[k] = f(2 * math.pi * k / nFft);
    }
    return t;
  }

  /// Slaney-normalised triangular mel filters (librosa.filters.mel defaults).
  static List<Float64List> _makeMelBank() {
    double hzToMel(double f) {
      const fSp = 200.0 / 3;
      const minLogHz = 1000.0;
      final minLogMel = minLogHz / fSp;
      final logStep = math.log(6.4) / 27.0;
      return f >= minLogHz
          ? minLogMel + math.log(f / minLogHz) / logStep
          : f / fSp;
    }

    double melToHz(double m) {
      const fSp = 200.0 / 3;
      const minLogHz = 1000.0;
      final minLogMel = minLogHz / fSp;
      final logStep = math.log(6.4) / 27.0;
      return m >= minLogMel
          ? minLogHz * math.exp(logStep * (m - minLogMel))
          : fSp * m;
    }

    final minMel = hzToMel(0);
    final maxMel = hzToMel(8000);
    final melPoints = List<double>.generate(
      nMels + 2,
      (i) => melToHz(minMel + (maxMel - minMel) * i / (nMels + 1)),
    );
    final fftFreqs = List<double>.generate(
      nBins,
      (b) => b * sampleRate / nFft,
    );
    final bank = <Float64List>[];
    for (var m = 0; m < nMels; m++) {
      final lower = melPoints[m];
      final centre = melPoints[m + 1];
      final upper = melPoints[m + 2];
      final enorm = 2.0 / (upper - lower);
      final w = Float64List(nBins);
      for (var b = 0; b < nBins; b++) {
        final f = fftFreqs[b];
        final down = (f - lower) / (centre - lower);
        final up = (upper - f) / (upper - centre);
        final v = math.min(down, up);
        w[b] = v > 0 ? v * enorm : 0;
      }
      bank.add(w);
    }
    return bank;
  }

  /// In-place iterative radix-2 FFT of length nFft.
  static void _fft(Float64List re, Float64List im) {
    final n = re.length;
    for (var i = 1, j = 0; i < n; i++) {
      var bit = n >> 1;
      for (; j & bit != 0; bit >>= 1) {
        j ^= bit;
      }
      j ^= bit;
      if (i < j) {
        final tr = re[i];
        re[i] = re[j];
        re[j] = tr;
        final ti = im[i];
        im[i] = im[j];
        im[j] = ti;
      }
    }
    for (var len = 2; len <= n; len <<= 1) {
      final half = len >> 1;
      final step = n ~/ len;
      for (var i = 0; i < n; i += len) {
        for (var j = 0; j < half; j++) {
          final wr = _cos[j * step];
          final wi = _sin[j * step];
          final a = i + j;
          final b = a + half;
          final vr = re[b] * wr - im[b] * wi;
          final vi = re[b] * wi + im[b] * wr;
          re[b] = re[a] - vr;
          im[b] = im[a] - vi;
          re[a] += vr;
          im[a] += vi;
        }
      }
    }
  }
}
