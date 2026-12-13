// Tests sur PC de la géométrie de la monture (firmware/monture/modele.h).
//   g++ -std=c++17 -O1 -o test_modele firmware/tests/test_modele_monture.cpp && ./test_modele
#include <cstdio>
#include <cstdlib>
#include <initializer_list>
#include "../monture/modele.h"

using namespace modele;

static int echecs = 0;

static void verifier(bool ok, const char *quoi) {
  if (!ok) { std::printf("ECHEC : %s\n", quoi); echecs++; }
}

static bool proche(double a, double b, double tol) { return fabs(a - b) <= tol; }

int main() {
  // Jour julien : J2000.0 et l'exemple 7.a de Meeus (4,81 octobre 1957).
  verifier(proche(jourJulien(2000, 1, 1, 12.0), 2451545.0, 1e-9), "JJ J2000");
  verifier(proche(jourJulien(1957, 10, 4, 0.81 * 24.0), 2436116.31, 1e-6), "JJ Meeus 7.a");

  // Temps sidéral : exemple 12.a de Meeus, 10 avril 1987 à 0 h TU, 13 h 10 min 46,3668 s à Greenwich.
  double tsl = tempsSideralLocalH(jourJulien(1987, 4, 10, 0.0), 0.0);
  verifier(proche(tsl, 13.0 + 10.0 / 60.0 + 46.3668 / 3600.0, 0.5 / 3600.0), "TSL Meeus 12.a");
  verifier(proche(tempsSideralLocalH(jourJulien(1987, 4, 10, 0.0), 30.0), norm24(tsl + 2.0), 1e-9), "TSL longitude");

  // Coordonnées mécaniques : aller-retour sur les deux côtés.
  for (char cote : {'W', 'E'}) {
    for (double dec = -80.0; dec <= 89.0; dec += 13.0) {
      double dm = decMecaDeg(dec, cote);
      verifier(coteDe(dm) == cote || dec == 90.0, "côté depuis decMeca");
      verifier(proche(decCielDeg(dm), dec, 1e-9), "Déc aller-retour");
    }
    verifier(proche(raCielH(raMecaH(3.5, cote), cote), 3.5, 1e-9), "AD aller-retour");
  }

  // Retournement : cible 6 min après le méridien, tube côté ouest.
  double ra = 13.0, dec = 47.0;
  double tslR = ra + 0.1;
  char cote = coteVoulu('W', angleHoraireH(tslR, ra), 0.05);
  verifier(cote == 'E', "retournement demandé");
  double raM0 = raMecaH(ra, 'W'), raM1 = raMecaH(ra, 'E');
  verifier(proche(thetaH(tslR, raM0), 0.1, 1e-9), "theta avant");
  verifier(proche(thetaH(tslR, raM1), -11.9, 1e-9), "theta après : contrepoids en bas");
  double dRa = deplacementRaH(tslR, raM0, raM1);
  verifier(proche(dRa, 12.0, 1e-9), "demi-tour de l'axe AD");
  verifier(proche(decMecaDeg(dec, 'E') - decMecaDeg(dec, 'W'), 86.0, 1e-9), "DEC passe par le pôle");

  // Recentrage juste après le méridien : pas de retournement sous l'hystérésis.
  verifier(coteVoulu('W', 0.03, 0.05) == 'W', "garde le côté sous l'hystérésis");
  verifier(coteVoulu('E', -0.03, 0.05) == 'E', "côté est gardé");
  verifier(coteVoulu('E', -2.0, 0.05) == 'W', "retour côté ouest pour une cible à l'est");

  // Le chemin le plus court ferait passer le contrepoids par le haut (+6 h) : on fait le grand tour.
  double tslX = 0.0;
  double a0 = norm24(tslX - 5.0);     // theta = +5 h (contrepoids presque en haut)
  double a1 = norm24(tslX + 17.0);    // theta = -17 h
  verifier(proche(thetaH(tslX, a0), 5.0, 1e-9) && proche(thetaH(tslX, a1), -17.0, 1e-9), "theta test");
  verifier(proche(deplacementRaH(tslX, a0, a1), 22.0, 1e-9), "évite le contrepoids en haut");

  // Butée : côté ouest 20 min après le méridien avec une limite de 15 min.
  verifier(auDelaLimite(ra + 20.0 / 60.0, ra, 0.25), "butée côté ouest");
  verifier(!auDelaLimite(ra + 10.0 / 60.0, ra, 0.25), "pas de butée avant la limite");
  verifier(!auDelaLimite(ra - 3.0, ra, 0.25), "pas de butée avant le méridien");
  // Côté est, cible encore 20 min avant le méridien.
  verifier(auDelaLimite(ra - 20.0 / 60.0, raMecaH(ra, 'E'), 0.25), "butée côté est");
  verifier(!auDelaLimite(ra + 2.0, raMecaH(ra, 'E'), 0.25), "côté est après le méridien");

  // Position de départ : contrepoids en bas (theta = -6 h), tube côté ouest.
  verifier(proche(thetaH(7.25, raMecaDepartH(7.25)), -6.0, 1e-9), "départ : contrepoids en bas");
  verifier(coteDe(DEC_MECA_DEPART) == 'W', "départ côté ouest");
  // Parcage depuis le côté est après retournement : l'axe AD repasse par le contrepoids en bas.
  double raE = raMecaH(13.0, 'E');
  double dPark = deplacementRaH(13.1, raE, raMecaDepartH(13.1));
  verifier(proche(thetaH(13.1, raE) - dPark, -6.0, 1e-9) && fabs(dPark) < 12.0, "parcage depuis le côté est");

  if (echecs) { std::printf("%d échec(s)\n", echecs); return 1; }
  std::printf("modele.h : tout est bon\n");
  return 0;
}
