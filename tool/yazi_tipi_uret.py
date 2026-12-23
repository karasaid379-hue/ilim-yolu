"""ilim_ui yazı tiplerini üretir (yalnızca geliştirme sırasında, elle çalıştırılır).

Kaynak: google/fonts (OFL). Değişken yazı tiplerinden tuvalde kullanılan
ağırlıklar statik TTF olarak alınır; Latin + Latin Genişletilmiş (Türkçe) ve
Amiri için Arapça alt kümesi tutulur. Çalışma anında indirme yoktur.

Kullanım: uv run --with fonttools --with brotli python tool/yazi_tipi_uret.py <indirme_dizini> <cikti_dizini>
"""
import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools import subset

src, out = Path(sys.argv[1]), Path(sys.argv[2])
LATIN = "U+0020-007E,U+00A0-017F,U+0218-021B,U+02C6,U+02DC,U+2010-2015,U+2018-201E,U+2020-2022,U+2026,U+2030,U+2039,U+203A,U+20AC,U+2122,U+2190-2193,U+2212,U+00D7,U+2715,U+25CF"
ARABIC = LATIN + ",U+0600-06FF,U+0750-077F,U+08A0-08FF,U+FB50-FDFF,U+FE70-FEFF,U+200C-200F,U+2009,U+25CC"
NAMES = {400: "Regular", 300: "Light", 500: "Medium", 600: "SemiBold", 700: "Bold", 800: "ExtraBold", 900: "Black"}

# (klasör, dosya öneki, kaynak, ağırlıklar, aralık)
VAR = [
    ("Sora", "Sora", "Sora-var.ttf", [300, 400, 600, 700]),
    ("PlusJakartaSans", "PlusJakartaSans", "PJS-var.ttf", [400, 500, 600, 700, 800]),
    ("Baloo2", "Baloo2", "Baloo2-var.ttf", [600, 700, 800]),
    ("Nunito", "Nunito", "Nunito-var.ttf", [600, 700, 800, 900]),
    ("Manrope", "Manrope", "Manrope-var.ttf", [400, 500, 600, 700, 800]),
]
STATIC = [
    ("Amiri", "Amiri-Regular.ttf", "Amiri-Regular.ttf", ARABIC),
    ("Amiri", "Amiri-Bold.ttf", "Amiri-Bold.ttf", ARABIC),
    ("InstrumentSerif", "InstrumentSerif-Regular.ttf", "IS-Regular.ttf", LATIN),
    ("InstrumentSerif", "InstrumentSerif-Italic.ttf", "IS-Italic.ttf", LATIN),
]

def do_subset(font, unicodes, dest):
    opts = subset.Options()
    opts.layout_features = ["*"]
    opts.name_IDs = ["*"]
    opts.notdef_outline = True
    opts.glyph_names = False
    opts.hinting = False
    opts.drop_tables += ["DSIG"]
    s = subset.Subsetter(opts)
    s.populate(unicodes=subset.parse_unicodes(unicodes))
    s.subset(font)
    dest.parent.mkdir(parents=True, exist_ok=True)
    font.save(dest)
    print(dest.relative_to(out), dest.stat().st_size)

for folder, prefix, file, weights in VAR:
    for w in weights:
        f = TTFont(src / file)
        inst = instancer.instantiateVariableFont(f, {"wght": w}, updateFontNames=True)
        do_subset(inst, LATIN, out / folder / f"{prefix}-{NAMES[w]}.ttf")
for folder, name, file, uni in STATIC:
    do_subset(TTFont(src / file), uni, out / folder / name)
