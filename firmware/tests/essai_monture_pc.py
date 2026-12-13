"""Essais du firmware de monture compilé pour PC (monture_pc.cpp), en LX200 sur stdin/stdout.

    g++ -std=c++17 -O2 -o monture_pc firmware/tests/monture_pc.cpp
    python firmware/tests/essai_monture_pc.py ./monture_pc

L'horloge du firmware est accélérée 60 fois : un retournement de 2 min se fait en 2 s.
"""

import datetime
import os
import queue
import subprocess
import sys
import threading
import time

ACCELERE = 60.0
LON = 2.35          # est
LAT = 48.85


def jour_julien(t):
    return t.timestamp() / 86400.0 + 2440587.5


def tsl_h(t, lon=LON):
    d = jour_julien(t) - 2451545.0
    return ((280.46061837 + 360.98564736629 * d + lon) % 360.0) / 15.0


def hms(h):
    s = int(round((h % 24.0) * 3600)) % 86400
    return f"{s // 3600:02d}:{s // 60 % 60:02d}:{s % 60:02d}"


def dms(d):
    s = int(round(abs(d) * 3600))
    return f"{'-' if d < 0 else '+'}{s // 3600:02d}*{s // 60 % 60:02d}:{s % 60:02d}"


def lire_hms(t):
    h, m, s = t.split(":")
    return int(h) + int(m) / 60 + int(s) / 3600


def lire_dms(t):
    signe = -1 if t[0] == "-" else 1
    d, reste = t[1:].split("*")
    m, s = reste.split(":")
    return signe * (int(d) + int(m) / 60 + int(s) / 3600)


class Monture:
    def __init__(self, exe, compter_pas=False):
        env = dict(os.environ, GRAVITON_ACCELERE=str(ACCELERE))
        if compter_pas:
            env["GRAVITON_COMPTER_PAS"] = "1"
        self.p = subprocess.Popen([exe], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.PIPE if compter_pas else None, env=env, bufsize=0)
        self.q = queue.Queue()
        self._pas = (0, 0)
        threading.Thread(target=self._lire, daemon=True).start()
        if compter_pas:
            threading.Thread(target=self._lire_pas, daemon=True).start()

    def _lire_pas(self):
        for ligne in self.p.stderr:
            morceaux = ligne.decode("ascii", "replace").split()
            if len(morceaux) == 3 and morceaux[0] == "PAS":
                self._pas = (int(morceaux[1]), int(morceaux[2]))

    def pas_moteurs(self):
        """Pas réellement envoyés aux moteurs AD et DEC depuis le démarrage (signés par la broche DIR)."""
        time.sleep(0.15)
        return self._pas

    def _lire(self):
        while True:
            c = self.p.stdout.read(1)
            if not c:
                return
            self.q.put(c.decode("ascii"))

    def envoyer(self, cmd, reponse=None):
        """reponse : None (aucune), '1' (un caractère) ou '#' (jusqu'au #)."""
        while not self.q.empty():
            self.q.get()
        self.p.stdin.write(f":{cmd}#".encode("ascii"))
        self.p.stdin.flush()
        if reponse is None:
            time.sleep(0.02)
            return ""
        texte = ""
        while True:
            c = self.q.get(timeout=2.0)
            if reponse == "1":
                return c
            if c == "#":
                return texte
            texte += c

    def regler_heure(self, t):
        for c in ("SG+00", t.strftime("SC%m/%d/%y"), t.strftime("SL%H:%M:%S"),
                  f"Sg{int((-LON) % 360):03d}*{int(round(((-LON) % 360 % 1) * 60)):02d}",
                  f"St+{int(LAT):02d}*{int(round(LAT % 1 * 60)):02d}"):
            assert self.envoyer(c, "1") == "1", c

    def aller(self, ra_h, dec):
        assert self.envoyer(f"Sr{hms(ra_h)}", "1") == "1"
        assert self.envoyer(f"Sd{dms(dec)}", "1") == "1"
        assert self.envoyer("MS", "1") == "0"
        fin = time.time() + 20
        while self.envoyer("D", "#") != "" and time.time() < fin:
            time.sleep(0.05)

    def synchroniser(self, ra_h, dec):
        self.envoyer(f"Sr{hms(ra_h)}", "1")
        self.envoyer(f"Sd{dms(dec)}", "1")
        assert self.envoyer("CM", "#") == "Synced"

    def position(self):
        # :GS# donne l'AD et la Déc avec 5 décimales (:GR# arrondit à la seconde d'AD).
        s = self.statut()
        return float(s[2]), float(s[3])

    def statut(self):
        return self.envoyer("GS", "#").split(",")

    def fermer(self):
        self.p.stdin.close()
        self.p.wait(timeout=5)


def ecart_arcsec(a, b, dec):
    import math
    dra = ((a[0] - b[0] + 12) % 24 - 12) * 15 * 3600 * math.cos(math.radians(dec))
    return math.hypot(dra, (a[1] - b[1]) * 3600)


def essai_retournement(exe):
    m = Monture(exe)
    t = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
    m.regler_heure(t)
    tsl = tsl_h(t)
    m.synchroniser(tsl + 1.0, 40.0)           # pointe 1 h à l'est du méridien, tube côté ouest
    assert m.envoyer("Gm", "#") == "W"
    ra, dec = (tsl - 0.1) % 24, 47.0          # cible 6 min après le méridien
    ra = lire_hms(hms(ra))                    # :Sr ne transmet que la seconde d'AD
    m.aller(ra, dec)
    assert m.envoyer("Gm", "#") == "E", "le GOTO aurait dû retourner le tube"
    e = ecart_arcsec(m.position(), (ra, dec), dec)
    assert e < 3, f"cible manquée de {e:.1f} arcsec après retournement"
    # Guidage côté est : une impulsion nord doit toujours monter en déclinaison.
    d0 = m.position()[1]
    m.envoyer("Mgn2000")
    time.sleep(2.0 / ACCELERE + 0.3)
    d1 = m.position()[1]
    assert d1 - d0 > 10 / 3600, f"impulsion nord : Déc {d0:.5f} -> {d1:.5f}"
    m.envoyer("Mgs2000")
    time.sleep(2.0 / ACCELERE + 0.3)
    assert abs(m.position()[1] - d0) < 2 / 3600
    # Retour vers une cible à l'est : le tube repasse côté ouest.
    m.aller((tsl_h(t) + 2.0) % 24, 30.0)
    assert m.envoyer("Gm", "#") == "W"
    m.fermer()
    print("retournement au méridien : ok (", round(e, 1), " arcsec )")


def essai_butee(exe):
    m = Monture(exe)
    t = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
    m.regler_heure(t)
    tsl = tsl_h(t)
    m.synchroniser((tsl - 0.2) % 24, 40.0)    # 12 min après le méridien, côté ouest, suivi actif
    assert m.statut()[0] == "1"
    fin = time.time() + 15
    while m.statut()[7] != "1" and time.time() < fin:
        time.sleep(0.1)
    s = m.statut()
    assert s[7] == "1" and s[0] == "0", f"butée non déclenchée : {s}"
    # Le suivi est coupé : la position du tube ne bouge plus par rapport au sol.
    m.fermer()
    print("butée du méridien : ok")


def essai_depart_et_parc(exe):
    m = Monture(exe)
    t = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
    m.regler_heure(t)
    m.envoyer("hF")
    ra, dec = m.position()
    assert abs(dec - 90.0) < 1e-3, dec
    assert m.envoyer("Gm", "#") == "W"
    cible = ((tsl_h(t) - 0.5) % 24, 20.0)     # 30 min après le méridien : tube côté est
    m.aller(*cible)
    assert m.envoyer("Gm", "#") == "E"
    assert m.envoyer("hP", "1") == "1"
    fin = time.time() + 20
    while m.statut()[8] != "1" and time.time() < fin:
        time.sleep(0.05)
    s = m.statut()
    assert s[8] == "1" and s[0] == "0", f"parcage : {s}"
    assert abs(float(s[3]) - 90.0) < 1e-3 and s[6] == "W"
    assert m.envoyer("TQ", "1") == "1" and m.statut()[8] == "0"
    m.fermer()
    print("position de départ et parcage : ok")


def essai_sens_physique(exe):
    """Le sens réel des moteurs, comparé au suivi (qui suit le ciel vers l'ouest) : un GOTO vers l'ouest
    et le bouton O tournent le moteur AD dans le sens du suivi, un GOTO vers l'est et le bouton E dans
    l'autre ; N fait monter la déclinaison annoncée. Une erreur de signe ici envoie les GOTO en miroir."""
    m = Monture(exe, compter_pas=True)
    t = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
    m.regler_heure(t)
    tsl = tsl_h(t)
    m.synchroniser((tsl + 1.0) % 24, 30.0)          # 1 h à l'est du méridien, côté ouest
    a = m.pas_moteurs()[0]
    time.sleep(1.0)
    suivi = m.pas_moteurs()[0] - a
    assert suivi != 0, "le suivi ne fait pas tourner le moteur AD"
    signe = 1 if suivi > 0 else -1
    for nom, dh, attendu in (("ouest", -0.5, 1), ("est", +0.5, -1)):
        a = m.pas_moteurs()[0]
        ra, dec = m.position()
        m.aller((ra + dh) % 24, dec)
        d = m.pas_moteurs()[0] - a
        assert d * signe * attendu > 0, f"GOTO vers l'{nom} : moteur AD {d:+d} pas, suivi {suivi:+d}"
    for bouton, attendu in (("w", 1), ("e", -1)):
        a = m.pas_moteurs()[0]
        m.envoyer("RC"); m.envoyer(f"M{bouton}")
        time.sleep(0.5)
        m.envoyer("Q")
        d = m.pas_moteurs()[0] - a
        assert d * signe * attendu > 0, f"bouton {bouton.upper()} : moteur AD {d:+d} pas, suivi {suivi:+d}"
    d0 = m.position()[1]
    m.envoyer("RC"); m.envoyer("Mn")
    time.sleep(0.5)
    m.envoyer("Q")
    assert m.position()[1] > d0, "le bouton N n'a pas fait monter la déclinaison"
    m.fermer()
    print("sens physique des moteurs (GOTO, raquette) : ok")


def essai_pole(exe):
    """Maintenir N près du pôle s'arrête au pôle, sans faire changer le tube de côté."""
    m = Monture(exe)
    m.synchroniser(6.0, 89.0)
    m.envoyer("RS"); m.envoyer("Mn")
    time.sleep(2.0 / ACCELERE + 0.5)
    m.envoyer("Q")
    s = m.statut()
    assert s[6] == "W" and abs(float(s[3]) - 90.0) < 1e-3, f"au pôle : {s}"
    m.envoyer("RS"); m.envoyer("Ms")
    time.sleep(0.3)
    m.envoyer("Q")
    assert float(m.statut()[3]) < 90.0
    m.fermer()
    print("arrêt au pôle : ok")


def essai_homme_mort(exe):
    """Avec :hW#, un mouvement manuel non reconfirmé s'arrête ; sans, il continue (NINA, ASCOM…)."""
    m = Monture(exe, compter_pas=True)
    m.synchroniser(6.0, 30.0)
    m.envoyer("RC"); m.envoyer("Ms")
    time.sleep(3.0 / ACCELERE + 0.3)
    a = m.pas_moteurs()[1]
    time.sleep(0.5)
    assert m.pas_moteurs()[1] != a, "sans homme mort, le mouvement doit continuer"
    m.envoyer("Q")
    assert m.envoyer("hW1500", "1") == "1"
    m.envoyer("Ms")
    time.sleep(3.0 / ACCELERE + 0.3)       # plus de 1,5 s de temps monture sans nouvelle
    a = m.pas_moteurs()[1]
    time.sleep(0.5)
    assert m.pas_moteurs()[1] == a, "le mouvement aurait dû s'arrêter seul"
    m.envoyer("Ms")                        # reconfirmé à temps : il continue
    for _ in range(5):
        time.sleep(0.6 / ACCELERE)
        m.envoyer("Ms")
    a = m.pas_moteurs()[1]
    time.sleep(0.3 / ACCELERE)
    m.envoyer("Ms")
    assert m.pas_moteurs()[1] != a
    m.envoyer("Q")
    m.fermer()
    print("homme mort : ok")


def essai_sans_heure(exe):
    m = Monture(exe)
    m.synchroniser(10.0, 40.0)
    m.aller(9.0, 45.0)
    assert m.envoyer("Gm", "#") == "W"
    e = ecart_arcsec(m.position(), (9.0, 45.0), 45.0)
    assert e < 3, e
    m.fermer()
    print("sans heure, comportement de la v0.2 : ok")


def essai_vitesse_max(exe):
    """:XV<n># règle la vitesse max en direct (bornée à 1..360), :XV# la relit ; « rapide » la suit."""
    m = Monture(exe, compter_pas=True)
    m.synchroniser(6.0, 30.0)
    assert m.envoyer("XV", "#") == "064"
    assert m.envoyer("XV999", "1") == "1" and m.envoyer("XV", "#") == "360"
    assert m.envoyer("XV0", "1") == "1" and m.envoyer("XV", "#") == "001"
    vitesses = {}
    for v in (8, 16):
        assert m.envoyer(f"XV{v}", "1") == "1"
        m.envoyer("RS"); m.envoyer("Ms")
        time.sleep(0.3)
        a = m.pas_moteurs()[1]
        time.sleep(1.0)
        vitesses[v] = abs(m.pas_moteurs()[1] - a)
        m.envoyer("Q")
    r = vitesses[16] / max(1, vitesses[8])
    assert 1.6 < r < 2.4, (vitesses, r)
    assert m.envoyer("XV4", "1") == "1"    # baisser la vitesse max rabaisse aussi la vitesse manuelle en cours
    m.envoyer("Ms"); time.sleep(0.3)
    a = m.pas_moteurs()[1]; time.sleep(1.0)
    r4 = abs(m.pas_moteurs()[1] - a) / max(1, vitesses[8])
    assert 0.3 < r4 < 0.7, r4
    m.envoyer("Q")
    m.fermer()
    print("vitesse max réglable (:XV) : ok")


if __name__ == "__main__":
    exe = sys.argv[1] if len(sys.argv) > 1 else "monture_pc"
    essai_retournement(exe)
    essai_butee(exe)
    essai_depart_et_parc(exe)
    essai_sens_physique(exe)
    essai_pole(exe)
    essai_homme_mort(exe)
    essai_sans_heure(exe)
    essai_vitesse_max(exe)
