"""A6 ses dosyalarını üretir (19 efekt WAV + 2 arka plan döngüsü MP3).

Kullanım:
    uv run --with numpy --with soundfile --with soxr \
        python -I tool/ses_uret.py <paket-kök> <çıktı-klasörü>

<paket-kök> altında açılmış paketler beklenir (hepsi CC0):
    interface/  Kenney "Interface Sounds"
        https://opengameart.org/content/interface-sounds
    nature/     australwaves "CC0 Nature, Rain & Water Ambiences"
        https://opengameart.org/content/cc0-nature-rain-water-ambiences-11-long-field-recordings-%C2%B7-52-min

Düğme, şık, doğru, seri, damla, yıldız ve bar sesleri ile
`background_soft_tone` hiçbir kayıt kullanmaz; bu betik sentezler. Bir doğru
cevabın çevresinde art arda çalanlar aynı gamdandır (do majör pentatonik):
üst üste gelseler de uyumlu kalırlar.
Ses kuralları: packages/ilim_audio/docs/OKU-BENI.md.
"""

import glob
import os
import sys

import numpy as np
import soundfile as sf
import soxr

SR = 44100
PEAK = 10 ** (-1.05 / 20)  # -1 dBTP (yuvarlama payıyla)
EFFECT_RMS = 10 ** (-11 / 20)  # en yüksek 50 ms penceresi
LOOP_SECONDS = 60
CROSSFADE_SECONDS = 6


def find(root, name):
    hits = glob.glob(os.path.join(root, "**", name), recursive=True)
    if len(hits) != 1:
        sys.exit(f"{name}: {len(hits)} dosya bulundu, 1 bekleniyordu")
    return hits[0]


def mono(x, sr):
    x = x.mean(axis=1)
    return x if sr == SR else soxr.resample(x, sr, SR, quality="VHQ")


def trim(x):
    """Baştaki ve sondaki sessizliği (-40 dB altı) atar."""
    loud = np.where(np.abs(x) > 0.01 * np.abs(x).max())[0]
    return x[loud[0] : loud[-1] + 1]


def pitch(x, semitones):
    """Yeniden örnekleyerek perde değiştirir (süre de ters oranda değişir)."""
    if semitones == 0:
        return x
    return soxr.resample(x, SR * 2 ** (semitones / 12), SR, quality="VHQ")


def layer(*parts):
    """(ses, başlangıç ms, kazanç) parçalarını üst üste koyar."""
    placed = [(x, int(SR * ms / 1000), g) for x, ms, g in parts]
    out = np.zeros(max(at + len(x) for x, at, _ in placed))
    for x, at, g in placed:
        out[at : at + len(x)] += x * g
    return out


def fade(x, in_ms=3, out_ms=8):
    x = x.copy()
    n_in, n_out = int(SR * in_ms / 1000), int(SR * out_ms / 1000)
    x[:n_in] *= np.linspace(0, 1, n_in)
    x[-n_out:] *= np.linspace(1, 0, n_out)
    return x


def true_peak(x):
    return np.abs(soxr.resample(x, SR, SR * 4, quality="VHQ")).max()


def level(x):
    """Ortak yüksekliğe getirir; tepe sınırı aşılırsa tepeye göre kısar."""
    win = min(len(x), int(SR * 0.05))
    power = np.convolve(x * x, np.ones(win) / win, mode="valid").max()
    x = x * (EFFECT_RMS / np.sqrt(power))
    return x * min(1.0, PEAK / true_peak(x))


def effect(x, max_ms):
    """Kırpar, süre sınırına keser, 2–10 ms fade uygular ve düzeyler."""
    x = trim(x)[: int(SR * max_ms / 1000)]
    short = len(x) < SR * 0.2
    return level(fade(x, 2 if short else 3, 8 if short else 10))


# Do majör pentatonik (Hz).
C5, E5, G5, A5, C6, D6, E6, G6, C7 = (
    523.25, 659.26, 783.99, 880.00, 1046.50, 1174.66, 1318.51, 1567.98, 2093.00)


def note(hz, ms, decay_ms, attack_ms=6, warmth=0.18, glide_from=None, glide_ms=60):
    """Yumuşak tokmak sesi: yuvarlak giriş, üstel sönüm, az üst ses.

    [glide_from] verilirse perde oradan [hz]'e kayarak bağlanır.
    """
    t = np.arange(int(SR * ms / 1000)) / SR
    freq = np.full_like(t, hz)
    if glide_from is not None:
        u = np.clip(t / (glide_ms / 1000), 0, 1)
        freq = glide_from * (hz / glide_from) ** (u * u * (3 - 2 * u))
    phase = 2 * np.pi * np.cumsum(freq) / SR
    decay = np.exp(-t * 1000 / decay_ms)
    x = np.sin(phase) * decay
    x += warmth * np.sin(2 * phase) * decay ** 2
    x += warmth * 0.2 * np.sin(3 * phase) * decay ** 3
    n = int(SR * attack_ms / 1000)
    x[:n] *= 0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n))
    m = int(SR * min(40, ms / 3) / 1000)
    x[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m))
    return x


def streak(level):
    """x2 "seriye bağlandı": iki nota kayarak birleşir. x3…x6 "üst üste":
    üç notalık yükselen dizi, her seviyede gamın bir basamağı yukarıda."""
    if level == 2:
        return layer((note(E5, 330, 150, 14, 0.06), 0, 0.5),
                     (note(A5, 330, 130, 14, 0.06, glide_from=E5, glide_ms=110), 0, 1.0))
    scale = (G5, A5, C6, D6, E6, G6)
    a, b, c = scale[level - 3], scale[level - 2], scale[level - 1]
    return layer((note(a, 150, 60, 8, 0.06), 0, 0.6),
                 (note(b, 170, 70, 8, 0.06), 65, 0.75),
                 (note(c, 210, 95, 8, 0.06), 130, 1.0))


def effects(root):
    def k(name):
        x, sr = sf.read(find(os.path.join(root, "interface"), name + ".ogg"), always_2d=True)
        return trim(mono(x, sr))

    chime = k("confirmation_001")  # yükselen çan
    run = k("confirmation_004")  # yükselen ışıltı dizisi
    out = {
        "start": (k("confirmation_002"), 600),
        "countdown_tick": (k("glass_002"), 120),
        "countdown_last": (pitch(k("glass_001"), 5), 150),
        # Doğru: iki notalı, sıcak "din-don"; seri başlamadan söner.
        "correct": (layer((note(C5, 200, 85), 0, 0.8), (note(G5, 260, 90), 85, 1.0)), 400),
        "wrong": (k("bong_001"), 350),
        "time_up": (k("question_004"), 300),
        "bonus_drop_landed": (note(C6, 220, 60, 5, 0.05, glide_from=G5, glide_ms=35), 250),
        "bar_filled": (
            layer((note(C5, 540, 220, 20), 0, 1.0), (note(G5, 480, 200, 20), 60, 0.8),
                  (note(E6, 420, 170, 20, 0.05), 120, 0.5)),
            600,
        ),
        "bar_overflowed": (
            layer(*((note(hz, 260, 110, 8, 0.08), i * 80, 0.7 + 0.06 * i)
                    for i, hz in enumerate((C5, E5, G5, C6, E6)))),
            800,
        ),
        "star_lit": (
            layer((note(E6, 220, 90, 8, 0.04), 0, 0.8), (note(G6, 220, 90, 8, 0.04), 80, 0.7),
                  (note(C7, 330, 120, 8, 0.03), 160, 0.55)),
            700,
        ),
        "round_end": (
            layer((chime, 0, 0.9), (pitch(chime, 4), 230, 0.9), (pitch(chime, 7), 420, 1.0),
                  (run, 580, 0.6)),
            1500,
        ),
        # Dokunuşlar: tınısı kısa ve tok, sert başlangıcı ve tizi yok.
        "button_tap": (note(C5, 75, 16, 5, 0.05), 80),
        "answer_select": (note(E5, 95, 22, 5, 0.05), 100),
        "badge_earned": (layer((pitch(chime, 7), 0, 0.9), (pitch(run, 2), 170, 1.0)), 1000),
    }
    for step in range(2, 7):
        out[f"streak_x{step}"] = (streak(step), 500)
    return {name: effect(x, ms) for name, (x, ms) in out.items()}


def segment(root, name, start, seconds):
    path = find(os.path.join(root, "nature"), name)
    sr = sf.info(path).samplerate
    x, _ = sf.read(path, start=int(start * sr), frames=int(seconds * sr), always_2d=True)
    return mono(x, sr)


def seamless(x):
    """Sondaki fazlalığı başa çapraz geçişle katar; döngü dikişsiz olur."""
    body, fold = SR * LOOP_SECONDS, SR * CROSSFADE_SECONDS
    out = x[:body].copy()
    t = np.linspace(0, np.pi / 2, fold)
    out[:fold] = x[:fold] * np.sin(t) + x[body : body + fold] * np.cos(t)
    return out


def loop_level(x, rms_db):
    """Döngüyü [rms_db] düzeyine getirir; taşan tepeleri yumuşakça sınırlar.

    Sınırlayıcı örnek başınadır (belleği yok), bu yüzden döngü dikişini bozmaz.
    """
    x = x - x.mean()
    x = x * (10 ** (rms_db / 20) / np.sqrt(np.mean(x * x)))
    knee, top = 0.5, PEAK - 0.5
    over = np.abs(x) > knee
    x[over] = np.sign(x[over]) * (knee + top * np.tanh((np.abs(x[over]) - knee) / top))
    return x * min(1.0, PEAK / true_peak(x))


def breathe(x, seconds=2.5, floor=0.03):
    """Döngünün başını ve sonunu yavaşça kısar: dikiş, iki dalga (iki soluk)
    arasındaki sakin ana gelir; MP3 kodlayıcı boşluğu da orada kalır."""
    n = int(SR * seconds)
    ramp = floor + (1 - floor) * (0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n)))
    x = x.copy()
    x[:n] *= ramp
    x[-n:] *= ramp[::-1]
    return x


def soften(x, low_hz, high_hz):
    """Uğultuyu ([low_hz] altı) ve hışırtıyı ([high_hz] üstü) yumuşakça kısar."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    gain = 1 / np.sqrt(1 + (f / high_hz) ** 4)
    gain *= (f / low_hz) ** 2 / np.sqrt(1 + (f / low_hz) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * gain, len(x))


def nature(root):
    """Ağır ağır gelen deniz dalgası + uzakta orman (rüzgâr, kuş)."""
    seconds = LOOP_SECONDS + CROSSFADE_SECONDS
    sea = soften(segment(root, "05_Ocean_Surf_Chuburna.mp3", 321, seconds), 90, 1100)
    forest = soften(segment(root, "08_Autumn_Forest_Morasko.mp3", 15, seconds), 150, 3500)
    rms = lambda v: np.sqrt(np.mean(v * v))
    # Dal çıtırtıları: ani tepeler ormanın kendi düzeyine yaslanır.
    top = 3 * rms(forest)
    forest = top * np.tanh(forest / top)
    n = min(len(sea), len(forest))
    mix = sea[:n] + forest[:n] * (rms(sea) / rms(forest)) * 10 ** (-10 / 20)
    return breathe(loop_level(seamless(mix), -20))


def soft_tone():
    """Çok yavaş soluk alan dört uyumlu ses kümesi; ritim ve ezgi yok.

    Kümeler 15 sn arayla birbirine erir. Bütün frekanslar döngüye tam sığar ve
    pencereler döngü boyunca çevrimseldir: dikiş yoktur.
    """
    n = SR * LOOP_SECONDS
    t = np.arange(n) / SR
    fit = lambda hz: round(hz * LOOP_SECONDS) / LOOP_SECONDS
    rng = np.random.default_rng(12345)
    chords = (
        (130.81, 196.00, 261.63, 329.63, 392.00),  # do
        (110.00, 164.81, 261.63, 329.63, 392.00),  # la minör 7
        (87.31, 174.61, 220.00, 261.63, 329.63),  # fa majör 7
        (98.00, 196.00, 261.63, 293.66, 392.00),  # sol, askıda
    )
    span = LOOP_SECONDS / len(chords)
    out = np.zeros(n)
    for i, chord in enumerate(chords):
        d = (t - i * span + LOOP_SECONDS / 2) % LOOP_SECONDS - LOOP_SECONDS / 2
        window = np.where(np.abs(d) < span, np.cos(np.pi * d / (2 * span)), 0) ** 2
        for hz, gain in zip(chord, (0.9, 1.0, 0.8, 0.5, 0.3)):
            for detune in (-0.12, 0.0, 0.12):
                p = rng.uniform(0, 2 * np.pi)
                w = 2 * np.pi * fit(hz + detune) * t + p
                out += window * gain * (np.sin(w) + 0.12 * np.sin(2 * w)) / 3
    return breathe(loop_level(out, -17))


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    root, target = sys.argv[1], sys.argv[2]
    os.makedirs(target, exist_ok=True)
    for name, x in sorted(effects(root).items()):
        path = os.path.join(target, name + ".wav")
        sf.write(path, x, SR, subtype="PCM_16")
        print(f"{name:20s} {len(x) / SR * 1000:5.0f} ms  tepe {20 * np.log10(true_peak(x)):5.1f} dBTP"
              f"  {os.path.getsize(path) / 1024:6.0f} KB")
    for name, x in (("background_nature", nature(root)), ("background_soft_tone", soft_tone())):
        path = os.path.join(target, name + ".mp3")
        # compression_level 0..1 -> 320..32 kbps; 0.89 ~ 64 kbps mono.
        sf.write(path, x, SR, format="MP3", subtype="MPEG_LAYER_III",
                 bitrate_mode="CONSTANT", compression_level=0.89)
        print(f"{name:20s} {len(x) / SR:5.0f} sn  {os.path.getsize(path) / 1024:6.0f} KB")


if __name__ == "__main__":
    main()
