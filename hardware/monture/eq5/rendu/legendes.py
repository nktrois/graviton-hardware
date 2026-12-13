"""Fond blanc + légendes à traits de rappel sur les rendus studio (style des figures du focuser)."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

DOSSIER = Path(sys.argv[1])
SORTIE = Path(sys.argv[2])
SORTIE.mkdir(parents=True, exist_ok=True)
POLICE = "C:/Windows/Fonts/segoeui.ttf"
ENCRE = (27, 35, 45)

LEGENDES = {
    "eq5_dec_studio": {"capot": "Motor cap\n(capot)", "lanterne": "Lantern\n(lanterne)",
                       "patte": "DEC bracket v0.7\n(2 × M4 + tongue)", "carter": "EQ5 DEC housing\n(measured envelope)"},
    "eq5_ra_studio": {"capot": "Motor cap\n(capot)", "lanterne": "Lantern\n(lanterne)",
                      "patte": "RA bracket v0.36\n(shoe in the pocket)", "carter": "Polar housing pocket\n(measured envelope)"},
    "eq5_eclate_studio": {"capot": "Motor cap (capot)", "moteur": "NEMA 17\n17HS15-1504S-X1",
                          "moyeu": "Motor hub\n(moyeu_nema)", "etoile": "TPU 95A spider\n(etoile)",
                          "lanterne": "Lantern\n(lanterne)", "noix": "Worm-shaft nut\n(noix_eq5)",
                          "patte": "DEC bracket v0.7"},
    "eq5_boitier_studio": {"couvercle": "Lid: vents, STOP button\nand 12 V indicator", "base": "Base with\ntripod strap tabs"},
    "eq5_boitier_eclate_studio": {"couvercle": "Lid (PETG, engraved)", "carte": "Uncut 150 × 100 mm perfboard\n(ESP32-C6 + 2 × TMC2209)",
                                  "base": "Base: USB-C window,\n12 V DC5521 jack"},
}


# Ancres posées à la main (fraction de l'image) quand la pièce est grande ou en partie cachée
FORCEES = {
    "eq5_dec_studio": {"patte": (0.565, 0.66), "carter": (0.73, 0.62)},
    "eq5_boitier_eclate_studio": {"carte": (0.52, 0.57), "base": (0.40, 0.76)},
    "eq5_boitier_studio": {"base": (0.40, 0.74)},
}


def rendre(nom):
    im = Image.open(DOSSIER / f"{nom}.png").convert("RGBA")
    # Le rattrapeur d'ombre laisse un voile presque transparent : on le retire, les vraies ombres restent.
    a = im.split()[3].point(lambda v: 0 if v < 14 else min(255, int((v - 14) * 255 / 241)))
    # Bords du rendu fondus : l'ombre ne s'arrête pas net au bord de l'image
    import numpy as np
    al = np.asarray(a, dtype=np.float32)
    hh, ww = al.shape
    fx = np.clip(np.minimum(np.arange(ww), ww - 1 - np.arange(ww)) / (0.12 * ww), 0, 1)
    fy = np.clip(np.minimum(np.arange(hh), hh - 1 - np.arange(hh)) / (0.10 * hh), 0, 1)
    fondu = np.minimum.outer(fy, fx) ** 1.5
    # On ne fond que l'ombre (zones peu opaques), jamais la pièce elle-même
    al = np.where(al > 200, al, al * fondu)
    im.putalpha(Image.fromarray(al.astype(np.uint8)))
    anc = json.loads((DOSSIER / f"{nom}.json").read_text())
    w, h = im.size
    for k, (fx, fy) in FORCEES.get(nom, {}).items():
        anc[k] = [fx * w, fy * h]
    marge = int(w * 0.75)
    fond = Image.new("RGBA", (w + 2 * marge, h), (255, 255, 255, 255))
    fond.alpha_composite(im, (marge, 0))
    taille = max(26, int(h * (0.046 if nom == "eq5_eclate_studio" else 0.07)))
    f = ImageFont.truetype(POLICE, taille)
    cx = marge + w / 2
    # Côté de chaque légende selon la position de l'ancre ; on espace verticalement les textes d'un même côté.
    items = []
    for k, txt in LEGENDES[nom].items():
        if k not in anc:
            continue
        x, y = anc[k][0] + marge, anc[k][1]
        items.append([k, txt, x, y, "g" if x < cx else "d"])
    calque = Image.new("RGBA", fond.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(calque)
    for cote in ("g", "d"):
        grp = sorted([i for i in items if i[4] == cote], key=lambda i: i[3])
        y_min = h * 0.06
        hauteur = taille * 2.9
        for it in grp:
            it.append(max(it[3], y_min))
            y_min = it[-1] + hauteur
        for k, txt, x, y, c, yt in grp:
            lignes = txt.split("\n")
            larg = max(d.textlength(l, font=f) for l in lignes)
            bloc_h = taille * 1.2 * len(lignes)
            if c == "g":
                xt = marge * 0.92 - larg
                xa = marge * 0.95
            else:
                xt = marge + w + marge * 0.08
                xa = marge + w + marge * 0.05
            ty = yt - bloc_h / 2
            for n, l in enumerate(lignes):
                lx = xt + (larg - d.textlength(l, font=f)) if c == "g" else xt
                d.text((lx, ty + n * taille * 1.2), l, font=f, fill=ENCRE + (255,))
            coude = (xa + (60 if c == "g" else -60), yt)
            d.line([(xa, yt), coude, (x, y)], fill=ENCRE + (255,), width=max(3, taille // 9))
            r = taille * 0.32
            d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, 255), outline=ENCRE + (255,), width=max(3, taille // 10))
    # Halo blanc sous les traits et le texte, comme sur les figures du focuser
    halo = calque.split()[3].filter(ImageFilter.MaxFilter(9))
    blanc = Image.new("RGBA", fond.size, (255, 255, 255, 0))
    blanc.putalpha(halo.point(lambda a: 230 if a > 0 else 0))
    fond.alpha_composite(blanc)
    fond.alpha_composite(calque)
    # Recadrage : on retire le blanc inutile
    gris = fond.convert("L").point(lambda v: 255 if v < 250 else 0)
    b = gris.getbbox()
    m = int(h * 0.03)
    fond = fond.crop((max(b[0] - m, 0), max(b[1] - m, 0), min(b[2] + m, fond.width), min(b[3] + m, fond.height)))
    fond.convert("RGB").save(SORTIE / f"{nom}.png", optimize=True)
    print(nom, fond.size)


for n in LEGENDES:
    if (DOSSIER / f"{n}.png").exists():
        rendre(n)
