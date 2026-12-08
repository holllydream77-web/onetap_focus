"""Generate a seamlessly looping PLACEHOLDER rain WAV (44.1 kHz, 16-bit, mono).

Rain = filtered noise bed (band-limited, slightly tilted) + random droplet
transients (short decaying resonant bursts). The tail is equal-power
cross-faded into the head so the loop point has no click (same technique as
gen_brown_noise.py). Pure synthetic -> no copyright.
TODO(audio): replace assets/sounds/rain.wav with a real CC0 recording
(a .mp3 also works: see lib/config/sounds.dart).
"""
import wave
import numpy as np

SR = 44100
LOOP_SECONDS = 20
FADE_SECONDS = 2.0
PEAK = 0.60
DROPS_PER_SECOND = 55

L = SR * LOOP_SECONDS
F = int(SR * FADE_SECONDS)
N = L + F
rng = np.random.default_rng(20261209)

# --- noise bed: white noise shaped in the frequency domain ---
spec = np.fft.rfft(rng.standard_normal(N))
f = np.fft.rfftfreq(N, 1 / SR)
gain = (f / (f + 400.0)) ** 2                 # high-pass ~400 Hz
gain *= 1.0 / (1.0 + (f / 8000.0) ** 4)       # low-pass ~8 kHz
gain *= 1.0 / np.maximum(f / 1000.0, 1.0) ** 0.35   # gentle tilt (softer highs)
bed = np.fft.irfft(spec * gain, N)
bed /= np.abs(bed).max()
# slow, subtle intensity variation (gusts)
t_all = np.arange(N) / SR
mod = 1.0 + 0.12 * np.sin(2 * np.pi * 0.13 * t_all + 1.0) + 0.08 * np.sin(2 * np.pi * 0.31 * t_all + 2.0)
bed *= mod

# --- droplets: random resonant bursts ---
drops = np.zeros(N)
n_drops = int(DROPS_PER_SECOND * N / SR)
starts = rng.integers(0, N - 1200, n_drops)
for s in starts:
    dur = int(rng.uniform(0.004, 0.014) * SR)
    t = np.arange(dur) / SR
    freq = rng.uniform(1800, 6500)
    tau = rng.uniform(0.0012, 0.004)
    amp = rng.uniform(0.15, 1.0) ** 2
    burst = np.sin(2 * np.pi * freq * t) * np.exp(-t / tau)
    burst += 0.5 * rng.standard_normal(dur) * np.exp(-t / (tau * 0.6))
    drops[s:s + dur] += amp * burst
drops /= np.abs(drops).max()

x = 0.55 * bed + 0.45 * drops
x -= x.mean()

# --- seamless loop: equal-power cross-fade of the tail into the head ---
t = np.linspace(0.0, 1.0, F, endpoint=False)
w_in, w_out = np.sin(t * np.pi / 2), np.cos(t * np.pi / 2)
out = x[:L].copy()
out[:F] = x[L:L + F] * w_out + x[:F] * w_in
out -= out.mean()
out *= PEAK / np.abs(out).max()

pcm = np.round(out * 32767).astype('<i2')
with wave.open('rain.wav', 'wb') as wf:
    wf.setnchannels(1); wf.setsampwidth(2); wf.setframerate(SR)
    wf.writeframes(pcm.tobytes())

d = np.abs(np.diff(out))
print('seconds', L / SR, 'RMS dBFS %.1f' % (20 * np.log10(np.sqrt((out ** 2).mean()))))
print('step mean %.5f p99 %.5f max %.5f' % (d.mean(), np.percentile(d, 99), d.max()))
print('loop-point step %.5f' % abs(out[0] - out[-1]))
