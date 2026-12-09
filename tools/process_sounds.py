"""Cut a steady excerpt, make a seamless loop (2 s equal-power crossfade of the
tail into the head), loudness-match to brown_noise.wav, limit true peak, encode
44.1 kHz stereo 128 kbps CBR MP3 with LAME (Xing/LAME gapless header)."""
import subprocess, numpy as np, pyloudnorm as pyln, sys, os
from scipy.signal import resample_poly
SR = 44100
LOOP = 28.0          # final loop length (s)
FADE = 2.0           # crossfade (s)
TARGET_LUFS = -21.3  # brown_noise.wav is -24.3 LUFS mono = -21.3 LUFS when played dual-mono
TP_LIMIT = -1.5      # dBTP ceiling
# name: (source file, excerpt start in s, loudness offset in LU vs TARGET_LUFS, lowpass Hz or None)
# Source files are the Freesound/Commons downloads listed in tools/sound_licenses.txt,
# kept in a raw/ folder next to this script (named fs_<freesound id>.mp3).
JOBS = {
    'rain':      ('raw/fs_725603.mp3', 151.0, 0.0, None),
    'fireplace': ('raw/fs_444127.mp3', 76.0, 0.0, None),
    'cafe':      ('raw/fs_233285.mp3', 100.0, 0.0, 8000),   # v2: calm murmur, gentle lowpass tames residual clinks
    'waves':     ('raw/fs_463250.mp3', 153.0, 0.0, None),
    'forest':    ('raw/fs_544889.mp3', 58.0, -2.5, None),   # v3: wind/leaves + soft small-bird song, no crows; 2.5 LU quieter
}
def load(f, start, dur, lowpass=None):
    af = 'aresample=resampler=soxr:precision=28' + (f',lowpass=f={lowpass}:p=2' if lowpass else '')
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(start), '-t', str(dur), '-i', f,
                          '-af', af, '-ac', '2', '-ar', str(SR),
                          '-f', 'f32le', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, 2).astype(np.float64)
def true_peak_db(x):
    up = resample_poly(x, 4, 1, axis=0)
    return 20 * np.log10(np.abs(up).max() + 1e-12)
def make_loop(x):
    L, F = int(LOOP * SR), int(FADE * SR)
    x = x[:L + F]
    assert len(x) == L + F, len(x)
    t = np.linspace(0, np.pi / 2, F)[:, None]
    y = x[:L].copy()
    y[:F] = x[L:L + F] * np.cos(t) + x[:F] * np.sin(t)
    return y - y.mean(0)
def limit_loop_safe(y, ceiling_db):
    """Look-ahead peak limiter computed circularly (the loop wraps), on the
    4x-oversampled peak envelope so the true peak stays under the ceiling."""
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    c = 10 ** (ceiling_db / 20)
    up = np.abs(resample_poly(y, 4, 1, axis=0)).max(1)
    peak = up.reshape(-1, 4).max(1)[:len(y)]
    win = int(0.004 * SR)                                   # 4 ms look-ahead/hold
    env = maximum_filter1d(peak, size=2 * win + 1, mode='wrap')
    g = np.minimum(1.0, c / np.maximum(env, 1e-9))
    rel = int(0.060 * SR)                                   # smooth recovery
    g = np.minimum(g, uniform_filter1d(g, size=rel, mode='wrap'))
    g = uniform_filter1d(g, size=win, mode='wrap')
    return y * g[:, None]

def encode(y, out):
    wav = out[:-4] + '_master.wav'
    pcm = np.clip(y, -1, 1)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', '2', '-i', '-',
                    '-c:a', 'pcm_s16le', wav], input=pcm.astype(np.float64).tobytes(), check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-c:a', 'libmp3lame', '-b:a', '128k',
                    '-abr', '0', '-ar', str(SR), '-ac', '2', '-write_xing', '1', '-id3v2_version', '0',
                    '-map_metadata', '-1', out], check=True)
def main(outdir, only=None):
    os.makedirs(outdir, exist_ok=True)
    meter = pyln.Meter(SR)
    for name, (src, start, offset_lu, lp) in JOBS.items():
        if only and name not in only:
            continue
        x = load(src, start, LOOP + FADE + 0.5, lp)
        y = make_loop(x)
        target = TARGET_LUFS + offset_lu
        g = target - meter.integrated_loudness(y)
        y = y * 10 ** (g / 20)
        tp = true_peak_db(y)
        limited = tp > TP_LIMIT
        if limited:
            y = limit_loop_safe(y, TP_LIMIT - 0.3)
            y = y * 10 ** ((target - meter.integrated_loudness(y)) / 20)
            if true_peak_db(y) > TP_LIMIT:
                y = limit_loop_safe(y, TP_LIMIT - 0.3)
        out = os.path.join(outdir, name + '.mp3')
        encode(y, out)
        print(f'{name}: start={start}s gain={g:+.1f}dB truepeak_before_limit={tp:.1f}dBTP limited={limited} '
              f'final_LUFS(master)={meter.integrated_loudness(y):.1f} TP={true_peak_db(y):.1f}')
if __name__ == '__main__':
    # usage: python process_sounds.py [outdir] [name ...]   (no names = all five)
    main(sys.argv[1] if len(sys.argv) > 1 else 'out', sys.argv[2:] or None)
