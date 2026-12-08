"""Generate the 6 "paid" ambient sounds as seamless-loop WAVs
(mono, 16-bit, 44.1 kHz) into assets/sounds/.

  pink_noise.wav, white_noise.wav  - release-quality mathematical noise
  fireplace.wav, cafe.wav, waves.wav, forest.wav
                                   - synthetic PLACEHOLDERS (to be replaced by
                                     real CC0 recordings before release)

Loop technique (same as gen_brown_noise.py): synthesise L + F samples, then
equal-power cross-fade the extra F tail samples into the first F samples, so
the last sample is followed by the sample that naturally follows it.
Pure synthetic -> no copyright.

Usage: python gen_paid_sounds.py [output_dir]
"""
import sys
import os
import wave
import numpy as np

SR = 44100
FADE_S = 2.0
F = int(SR * FADE_S)
OUT = sys.argv[1] if len(sys.argv) > 1 else '.'


def fft_filter(x, gain_fn):
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(spec * gain_fn(f), len(x))


def bandpass(x, lo, hi):
    return fft_filter(x, lambda f: (f / (f + lo)) ** 2 / (1 + (f / hi) ** 4))


def lowpass(x, hi):
    return fft_filter(x, lambda f: 1 / (1 + (f / hi) ** 4))


def smooth_env(rng, n, cutoff_hz):
    """Slowly varying positive envelope (0..1) from lowpassed noise."""
    e = lowpass(rng.standard_normal(n), cutoff_hz)
    e = (e - e.min()) / (e.max() - e.min())
    return e


def make_loop(x, L):
    """Equal-power cross-fade tail (x[L:L+F]) into the head."""
    t = np.linspace(0.0, 1.0, F, endpoint=False)
    w_in, w_out = np.sin(t * np.pi / 2), np.cos(t * np.pi / 2)
    out = x[:L].copy()
    out[:F] = x[L:L + F] * w_out + x[:F] * w_in
    return out - out.mean()


def finalize(name, out, rms_db, peak_limit=0.9):
    out = out * (10 ** (rms_db / 20) / np.sqrt((out ** 2).mean()))
    pk = np.abs(out).max()
    if pk > peak_limit:                      # gentle safety scale-down
        out *= peak_limit / pk
    pcm = np.round(out * 32767).astype('<i2')
    path = os.path.join(OUT, name)
    with wave.open(path, 'wb') as wf:
        wf.setnchannels(1); wf.setsampwidth(2); wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    d = np.abs(np.diff(out))
    print('%-16s %4.1fs RMS %5.1f dBFS peak %.2f  loop-step %.4f (p99 step %.4f)' % (
        name, len(out) / SR, 20 * np.log10(np.sqrt((out ** 2).mean())),
        np.abs(out).max(), abs(out[0] - out[-1]), np.percentile(d, 99)))


# ---------------------------------------------------------------- pink
def pink(seconds=20):
    L = SR * seconds; N = L + F
    rng = np.random.default_rng(101)
    x = fft_filter(rng.standard_normal(N),
                   lambda f: np.where(f < 20, 0, 1 / np.sqrt(np.maximum(f, 20))))
    return make_loop(x, L)


# ---------------------------------------------------------------- white
def white(seconds=20):
    L = SR * seconds; N = L + F
    rng = np.random.default_rng(102)
    x = rng.standard_normal(N)
    x = lowpass(x, 16000)                    # no ultrasonic harshness
    return make_loop(x, L)


# ---------------------------------------------------------------- fireplace
def fireplace(seconds=15):
    L = SR * seconds; N = L + F
    rng = np.random.default_rng(103)
    # low rumble + soft hiss bed, slowly breathing
    rumble = lowpass(rng.standard_normal(N), 90)
    rumble /= np.abs(rumble).max()
    hiss = bandpass(rng.standard_normal(N), 1200, 5000)
    hiss /= np.abs(hiss).max()
    breath = 0.7 + 0.3 * smooth_env(rng, N, 0.4)
    bed = (0.9 * rumble + 0.18 * hiss) * breath
    # crackles: clustered random bursts
    crack = np.zeros(N)
    rate = 0.2 + 1.8 * smooth_env(rng, N, 0.25)          # events/ms-ish density
    n_ev = int(SR * seconds * 0.0022 * N / L * 18)        # ~ 40/s base
    for s in rng.choice(N - 3000, size=n_ev, replace=False):
        if rng.random() > rate[s]:
            continue
        dur = int(rng.uniform(0.001, 0.02) * SR)
        t = np.arange(dur) / SR
        env = np.exp(-t / rng.uniform(0.0008, 0.006))
        burst = rng.standard_normal(dur) * env
        amp = rng.uniform(0.05, 1.0) ** 3
        crack[s:s + dur] += amp * burst
    crack = fft_filter(crack, lambda f: f / (f + 800))    # remove low thumps
    crack /= np.abs(crack).max()
    x = 0.55 * bed + 0.9 * crack
    return make_loop(x, L)


# ---------------------------------------------------------------- cafe
def cafe(seconds=15):
    L = SR * seconds; N = L + F
    rng = np.random.default_rng(104)
    murmur = np.zeros(N)
    for formant in (350, 700, 1200, 2200):               # several "voices"
        for _ in range(3):
            n = bandpass(rng.standard_normal(N), formant * 0.7, formant * 1.4)
            syl = smooth_env(rng, N, rng.uniform(2.5, 5.5)) ** 2
            murmur += n / np.abs(n).max() * syl * rng.uniform(0.4, 1.0)
    murmur = bandpass(murmur, 180, 3800)
    murmur /= np.abs(murmur).max()
    room = lowpass(rng.standard_normal(N), 500)
    room /= np.abs(room).max()
    x = murmur + 0.15 * room
    # occasional cup/spoon clinks
    clinks = np.zeros(N)
    t_ev = np.sort(rng.uniform(0.5 * SR, N - SR, int(seconds / 3.0)))
    for s in t_ev.astype(int):
        dur = int(0.35 * SR); t = np.arange(dur) / SR
        f0 = rng.uniform(2400, 5200)
        c = sum(a * np.sin(2 * np.pi * f0 * r * t) * np.exp(-t / (0.05 / r))
                for a, r in ((1.0, 1.0), (0.6, 2.32), (0.35, 3.9)))
        clinks[s:s + dur] += rng.uniform(0.25, 0.6) * c
    x = x + 0.5 * clinks / np.abs(clinks).max()
    return make_loop(x, L)


# ---------------------------------------------------------------- waves
def waves(seconds=15):
    L = SR * seconds; N = L + F
    rng = np.random.default_rng(105)
    t = np.arange(N) / SR
    swells = 3                                           # 3 swells per loop
    # envelope is exactly periodic over the loop length -> seamless swell
    ph = 2 * np.pi * swells * t / seconds
    env = (0.5 + 0.5 * np.sin(ph - 1.2)) ** 2.2
    env += 0.12 * (0.5 + 0.5 * np.sin(2 * ph + 0.7))
    env = 0.12 + env / env.max()
    body = lowpass(rng.standard_normal(N), 1400)
    body /= np.abs(body).max()
    foam = bandpass(rng.standard_normal(N), 1500, 7000)
    foam /= np.abs(foam).max()
    foam_env = np.clip((env - 0.55) / 0.45, 0, 1) ** 1.5  # foam on the crest
    x = body * env + 0.45 * foam * foam_env
    return make_loop(x, L)


# ---------------------------------------------------------------- forest
def forest(seconds=15):
    L = SR * seconds; N = L + F
    rng = np.random.default_rng(106)
    wind = lowpass(rng.standard_normal(N), 450)
    wind /= np.abs(wind).max()
    wind *= 0.25 + 0.75 * smooth_env(rng, N, 0.3)
    leaves = bandpass(rng.standard_normal(N), 2500, 7000)
    leaves /= np.abs(leaves).max()
    leaves *= 0.05 + 0.25 * smooth_env(rng, N, 0.35) ** 2
    x = wind + leaves
    birds = np.zeros(N)
    n_phr = int(seconds / 2.4)
    for s in rng.uniform(0.4 * SR, N - 1.2 * SR, n_phr).astype(int):
        f_base = rng.uniform(2200, 4600)
        pos = s
        for _ in range(rng.integers(2, 5)):              # chirps in a phrase
            dur = int(rng.uniform(0.07, 0.17) * SR)
            tt = np.arange(dur) / SR
            sweep = f_base * (1 + rng.uniform(-0.25, 0.4) * tt / (dur / SR))
            phase = 2 * np.pi * np.cumsum(sweep) / SR
            env = np.sin(np.pi * np.arange(dur) / dur) ** 2
            chirp = np.sin(phase) * env + 0.25 * np.sin(2 * phase) * env
            birds[pos:pos + dur] += rng.uniform(0.35, 1.0) * chirp
            pos += dur + int(rng.uniform(0.05, 0.14) * SR)
    x = x + 0.55 * birds / np.abs(birds).max()
    return make_loop(x, L)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    # target RMS (dBFS): brown_noise.wav is about -16.4
    finalize('pink_noise.wav', pink(20), -17.0)
    finalize('white_noise.wav', white(20), -23.0)   # white sounds louder: lower
    finalize('fireplace.wav', fireplace(15), -21.0)
    finalize('cafe.wav', cafe(15), -21.0)
    finalize('waves.wav', waves(15), -19.0)
    finalize('forest.wav', forest(15), -22.0)
