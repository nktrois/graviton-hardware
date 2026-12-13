#pragma once
#include <math.h>

// Géométrie d'une monture équatoriale allemande, sans dépendance Arduino (testée sur PC).
//
// Côté du pilier : 'W' = tube à l'ouest du pilier, pointe à l'est (avant le méridien),
//                  'E' = tube à l'est, pointe à l'ouest (après retournement).
// Coordonnées mécaniques : l'angle de l'axe AD et celui de l'axe DEC, exprimés comme si le tube
// était côté ouest. Côté est, l'axe AD a tourné de 12 h et l'axe DEC vaut 180° - Déc.
//   raMeca  = AD (côté W) ou AD - 12 h (côté E)
//   decMeca = Déc (côté W) ou 180° - Déc (côté E) ; decMeca > 90° <=> côté E
// Angle mécanique de l'axe AD : theta = TSL - raMeca. Contrepoids sous l'horizontale pour
// theta dans [-12 h, 0], tout droit en bas à -6 h, tout droit en haut à +6 h. On le range dans
// ]-18 h, +6 h] : un déplacement en ligne droite dans cet intervalle ne fait jamais passer le
// contrepoids par le haut.

namespace modele {

inline double norm24(double h) {
  h = fmod(h, 24.0);
  return h < 0.0 ? h + 24.0 : h;
}

// Jour julien (Meeus, chap. 7), calendrier grégorien, heure en temps universel.
inline double jourJulien(int an, int mois, int jour, double heureUT) {
  if (mois <= 2) { an -= 1; mois += 12; }
  int a = an / 100;
  int b = 2 - a + a / 4;
  return floor(365.25 * (an + 4716)) + floor(30.6001 * (mois + 1)) + jour + b - 1524.5 + heureUT / 24.0;
}

// Temps sidéral local en heures (longitude positive à l'est).
inline double tempsSideralLocalH(double jd, double lonEstDeg) {
  double d = jd - 2451545.0;
  double deg = fmod(280.46061837 + 360.98564736629 * d + lonEstDeg, 360.0);
  if (deg < 0.0) deg += 360.0;
  return deg / 15.0;
}

inline double angleHoraireH(double tslH, double raH) {
  double h = norm24(tslH - raH);
  return h > 12.0 ? h - 24.0 : h;   // ]-12, 12]
}

inline double thetaH(double tslH, double raMecaH) {
  double t = norm24(tslH - raMecaH);   // [0, 24[
  return t > 6.0 ? t - 24.0 : t;       // ]-18, 6]
}

inline char coteDe(double decMecaDeg) { return decMecaDeg > 90.0 ? 'E' : 'W'; }

inline double decCielDeg(double decMecaDeg) { return decMecaDeg > 90.0 ? 180.0 - decMecaDeg : decMecaDeg; }

inline double raCielH(double raMecaH, char cote) { return norm24(cote == 'E' ? raMecaH + 12.0 : raMecaH); }

inline double raMecaH(double raH, char cote) { return norm24(cote == 'E' ? raH - 12.0 : raH); }

inline double decMecaDeg(double decDeg, char cote) { return cote == 'E' ? 180.0 - decDeg : decDeg; }

// Côté choisi pour un GOTO : celui où le contrepoids reste en bas. On garde le côté actuel tant que
// la cible n'a pas dépassé le méridien de plus de `hysteresisH` (évite un retournement pour un
// simple recentrage au passage du méridien).
inline char coteVoulu(char coteActuel, double ahCibleH, double hysteresisH) {
  if (coteActuel == 'W') return ahCibleH > hysteresisH ? 'E' : 'W';
  return ahCibleH < -hysteresisH ? 'W' : 'E';
}

// Déplacement de l'axe AD (heures, signe de raMeca) pour aller de raMeca0 à raMeca1 sans faire
// passer le contrepoids par le haut.
inline double deplacementRaH(double tslH, double raMeca0, double raMeca1) {
  return thetaH(tslH, raMeca0) - thetaH(tslH, raMeca1);
}

// Position de départ et de parcage (comme OnStep) : contrepoids tout en bas, tube vers le pôle.
// theta = -6 h, axe DEC à 90°.
inline double raMecaDepartH(double tslH) { return norm24(tslH + 6.0); }
const double DEC_MECA_DEPART = 90.0;

// Vrai si le contrepoids est monté au-dessus de l'horizontale de plus de `limiteH` : tube côté W
// après le méridien (theta > 0) ou côté E avant (theta < -12 h). Le suivi doit s'arrêter avant
// que le tube ne touche le trépied.
inline bool auDelaLimite(double tslH, double raMecaH, double limiteH) {
  double t = thetaH(tslH, raMecaH);
  return t > limiteH || t < -12.0 - limiteH;
}

}  // namespace modele
