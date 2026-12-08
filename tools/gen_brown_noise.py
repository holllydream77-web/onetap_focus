"""Generate a seamlessly looping brown-noise WAV (44.1 kHz, 16-bit, mono).

Brown noise = integrated white noise. A leaky integrator keeps it DC-free,
then the mean is removed, the result is normalised, and the tail is
equal-power cross-faded into the head so the loop point has no click.
Pure synthetic noise -> no copyright.
"""
import wave
import numpy as np

SR = 44100
LOOP_SECONDS = 20
FADE_SECONDS = 2.0
LEAK = 0.998          # ~14 Hz high-pass corner on the integrator
PEAK = 0.60           # normalise peak to 60% of full scale (comfortable level)

L = SR * LOOP_SECONDS
F = int(SR * FADE_SECONDS)
rng = np.random.default_rng(20261208)

white = rng.standard_normal(L + F + SR)             # +1 s warm-up
y = np.empty_like(white)
acc = 0.0
for i, w in enumerate(white):                        # leaky integrator
    acc = acc * LEAK + w
    y[i] = acc
y = y[SR:]                                           # drop warm-up (filter settled)
y -= y.mean()                                        # DC removal

# Equal-power cross-fade: out[i] (i < F) blends x[L+i] (fade-in, continues the
# sample right after the last kept sample) with x[i] (fade-out).
t = np.linspace(0.0, 1.0, F, endpoint=False)
w_in, w_out = np.sin(t * np.pi / 2), np.cos(t * np.pi / 2)
out = y[:L].copy()
out[:F] = y[L:L + F] * w_out + y[:F] * w_in
# At i=0 out[0]=x[L]; the last sample is x[L-1] -> consecutive in the source,
# so wrap-around is continuous. Fade-in end (i=F) joins x[F] smoothly too.
out -= out.mean()
out *= PEAK / np.abs(out).max()

pcm = np.round(out * 32767).astype('<i2')
with wave.open('brown_noise.wav', 'wb') as wf:
    wf.setnchannels(1); wf.setsampwidth(2); wf.setframerate(SR)
    wf.writeframes(pcm.tobytes())

d = np.abs(np.diff(out))
print('samples', L, 'seconds', L / SR)
print('RMS dBFS %.1f' % (20*np.log10(np.sqrt((out**2).mean()))))
print('typical |step| mean %.5f  p99 %.5f max %.5f' % (d.mean(), np.percentile(d, 99), d.max()))
print('loop-point step |out[0]-out[-1]| = %.5f' % abs(out[0]-out[-1]))
