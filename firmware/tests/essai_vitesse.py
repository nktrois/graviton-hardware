"""Essai de vitesse max de la monture (firmware >= 0.3.5), sur le vrai matériel.

Pour chaque vitesse demandée, le script :
  1. règle la vitesse max par :XV<n># ;
  2. fait tourner l'axe en « rapide » dans un sens pendant N secondes, puis dans l'autre pendant N secondes ;
  3. attend que vous regardiez le repère (scotch sur l'axe) : s'il est revenu en face, aucun pas n'est perdu.

Le départ en manuel se fait sans rampe : c'est plus dur pour le moteur qu'un GOTO (qui accélère à 0,3 °/s²).
Une vitesse qui passe ici passe donc aussi en GOTO, à charge égale. Refaire l'essai avec le tube monté.

Sécurité : l'homme mort est activé (:hW1500#) et le mouvement est reconfirmé toutes les 0,5 s. Si le script
s'arrête (Ctrl+C, câble), l'axe s'arrête seul en 1,5 s. Le suivi sidéral est coupé pendant l'essai (:Td#).
Fermer Graviton avant (il tient le port série). Rester devant la monture : il n'y a pas encore de butées.

Exemple :
    py -3.11 essai_vitesse.py --port COM14 --axe ra --vitesses 64,96,128,192 --duree 5
"""
import argparse
import sys
import time

import serial  # pyserial

SIDERAL_ARCSEC_S = 15.041  # vitesse sidérale, secondes d'arc par seconde


def commande(port, cmd, reponse=False):
    """Envoie une commande LX200. reponse=True : lit jusqu'au '#' ou au premier caractère seul ('1'/'0')."""
    port.reset_input_buffer()
    port.write(cmd.encode("ascii"))
    if not reponse:
        return ""
    fin = time.time() + 1.0
    lu = b""
    while time.time() < fin:
        lu += port.read(port.in_waiting or 1)
        if lu.endswith(b"#") or lu in (b"1", b"0"):
            break
    return lu.decode("ascii", "replace")


def tourner(port, sens, duree):
    """sens = 'e'/'w' (AD) ou 'n'/'s' (DEC). Reconfirme le mouvement toutes les 0,5 s."""
    fin = time.time() + duree
    while time.time() < fin:
        commande(port, f":M{sens}#")
        time.sleep(0.5)
    commande(port, f":Q{sens}#")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--port", default="COM14")
    ap.add_argument("--axe", choices=["ra", "dec"], default="ra")
    ap.add_argument("--vitesses", default="64,96,128", help="liste en fois la vitesse sidérale, 1 à 360")
    ap.add_argument("--duree", type=float, default=5.0, help="secondes dans chaque sens")
    a = ap.parse_args()

    vitesses = [int(v) for v in a.vitesses.split(",")]
    aller, retour = ("w", "e") if a.axe == "ra" else ("n", "s")

    with serial.Serial(a.port, 9600, timeout=0.1) as port:
        time.sleep(2.0)  # la carte redémarre à l'ouverture du port
        version = commande(port, ":GVN#", reponse=True)
        print(f"Firmware : {version}")
        try:
            ok = tuple(int(x) for x in version.rstrip("#").split(".")) >= (0, 3, 5)
        except ValueError:
            ok = False
        if not ok:
            print("Il faut le firmware 0.3.5 ou plus (commande :XV).")
            return 1
        commande(port, ":hW1500#", reponse=True)
        commande(port, ":Td#", reponse=True)
        print("Suivi sidéral coupé. Mettez un repère (scotch + trait) sur l'axe testé.\n")

        try:
            for v in vitesses:
                commande(port, f":XV{v}#", reponse=True)
                lu = commande(port, ":XV#", reponse=True)
                commande(port, ":RS#")
                angle = v * SIDERAL_ARCSEC_S * a.duree / 3600.0
                input(f"[{v}×] firmware lit {lu}. Aller-retour de {angle:.1f}° sur {a.axe.upper()}. Entrée pour lancer…")
                tourner(port, aller, a.duree)
                time.sleep(1.5)
                tourner(port, retour, a.duree)
                time.sleep(1.0)
                print(f"[{v}×] Terminé. Le repère est-il revenu en face ? Moteur qui claque, siffle ou cale = trop vite.\n")
        except KeyboardInterrupt:
            print("\nArrêt demandé.")
        finally:
            commande(port, ":Q#")
            commande(port, ":XV64#", reponse=True)
            commande(port, ":RC#")
            print("Mouvements arrêtés, vitesse max remise à 64×, suivi toujours coupé (:TQ# ou Graviton pour le relancer).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
