#include "config.h"
#include "modele.h"
#ifdef AVEC_TMC_UART
#include "tmc2209.h"
#endif

// Contrôleur de monture équatoriale EQ5 (2 axes AD/DEC + suivi sidéral + PulseGuide + protocole LX200)
// Positions des axes en coordonnées mécaniques (voir modele.h) : axeRa.pos = AD du tube s'il était
// côté ouest, axeDec.pos = angle de l'axe DEC (au-delà de 90°, le tube est côté est).

static const double PAS_PAR_TOUR = (double)DENTS_ROUE * REDUCTION_EXTERNE * PAS_MOTEUR * MICROPAS;
static const double PAS_PAR_DEG  = PAS_PAR_TOUR / 360.0;
static const double PAS_PAR_ARCSEC = PAS_PAR_DEG / 3600.0;
static const double PAS_PAR_H    = PAS_PAR_TOUR / 24.0;
static const double V_SID_PAS_S  = PAS_PAR_TOUR / JOUR_SIDERAL_S;

enum ModeSuivi { SUIVI_ARRET = 0, SUIVI_SIDERAL = 1, SUIVI_LUNAIRE = 2 };

struct Axe {
  int pinStep;
  int pinDir;
  bool inverser;
  double pos;          // position courante en micropas (en coordonnées ciel si RA inclut le suivi)
  double cible;        // cible GoTo en micropas (valide si enGoto)
  double vitesse;      // vitesse courante en micropas/s (GoTo / manuel)
  bool enGoto;
  long guideRestantUs; // impulsion PulseGuide active
  int  guideSens;      // -1 ou +1
  bool niveauStep;
  unsigned long dernierUs;
  double accumFrac;
};

Axe axeRa  = {PIN_RA_STEP,  PIN_RA_DIR,  INVERSER_RA,  0, 0, 0, false, 0, 0, false, 0, 0};
Axe axeDec = {PIN_DEC_STEP, PIN_DEC_DIR, INVERSER_DEC, 0, 0, 0, false, 0, 0, false, 0, 0};

ModeSuivi modeSuivi = SUIVI_SIDERAL;
bool enSlew = false;
int vitesseManuelMult = 16;   // 1 = guidage, 16 = centrage, 64 = moyen ; « rapide » = vitesseMaxSid
// Vitesse max (GOTO, parc, « rapide »), en fois la vitesse sidérale. Réglable en direct par :XV<n># (1 à 360)
// pour chercher la limite de la monture ; revient à VITESSE_MAX_SIDERAL à chaque redémarrage.
double vitesseMaxSid = VITESSE_MAX_SIDERAL;
int manuelRa = 0;             // -1, 0, +1
int manuelDec = 0;
// Homme mort (:hW<ms>#, 0 = coupé) : un mouvement manuel s'arrête seul s'il n'est pas reconfirmé à temps.
// Graviton l'active et renvoie le mouvement tant que le bouton est tenu ; un logiciel qui envoie :Me#
// une seule fois puis :Qe# au relâché (NINA, ASCOM…) n'est pas concerné tant qu'il ne l'active pas.
unsigned long hommeMortMs = 0;
unsigned long dernierManuelMs = 0;
double compRaArcsecS = 0.0;   // compensation prédictive continue AD ("/s)
double compDecArcsecS = 0.0;  // compensation prédictive continue DEC ("/s)

// Cible LX200 mémorisée par :Sr et :Sd avant :MS ou :CM
double raCibleH = 0.0;
double decCibleDeg = 0.0;

// Heure et site reçus du PC (:SC date, :SL heure locale, :SG décalage TU, :Sg longitude, :St latitude)
int dateAn = 2026, dateMois = 1, dateJour = 1;
double heureLocaleH = 0.0;
double decalageTuH = 0.0;      // heure TU = heure locale + décalage (convention LX200)
double lonEstDeg = 0.0;
double latDeg = 45.0;
bool heureRecue = false, lonRecue = false;
double jd0 = 0.0;
unsigned long ms0 = 0;
bool butee = false;            // suivi coupé par la limite du méridien
bool parcage = false;          // GOTO vers la position de parc en cours : suivi coupé à l'arrivée
bool parquee = false;
unsigned long dernierControleMs = 0;

String cmd;
bool enTrame = false;

// ---------- bas niveau STEP / DIR ----------

static inline void impulsion(Axe &a, int sens) {
  bool dirHigh = (sens > 0) ^ a.inverser;
  digitalWrite(a.pinDir, dirHigh ? HIGH : LOW);
  delayMicroseconds(2);
  digitalWrite(a.pinStep, HIGH);
  delayMicroseconds(3);
  digitalWrite(a.pinStep, LOW);
  delayMicroseconds(3);
}

// sensCiel : sens du moteur quand la coordonnée de l'axe augmente. En DEC, +1. En AD, -1 : le suivi fait
// tourner le moteur dans le sens + en gardant l'AD constante, donc le moteur + emmène le tube vers
// l'ouest, là où l'AD est plus petite (dAD/dt = sidéral - vitesse du moteur).
void majAxe(Axe &a, double dt, double vitesseMoteur, double vitesseCiel, int sensCiel) {
  double vMot = vitesseMoteur;
  double vCiel = vitesseCiel;

  if (a.enGoto) {
    double ecart = a.cible - a.pos;
    if (fabs(ecart) < 0.8) {
      a.enGoto = false;
      a.vitesse = 0;
      a.pos = a.cible;   // moins d'un micropas : on se cale sur la cible (axe DEC pile à 90° au parc)
    } else {
      double vMax = vitesseMaxSid * (360.0 / 86164.0905) * PAS_PAR_DEG;
      double acc  = ACCEL_GOTO_DEG_S2  * PAS_PAR_DEG;
      double vFrein = sqrt(2.0 * acc * fabs(ecart));
      double vDesiree = (ecart > 0 ? 1.0 : -1.0) * min(vMax, max(60.0, vFrein));
      double dv = acc * dt;
      if (a.vitesse < vDesiree) a.vitesse = min(vDesiree, a.vitesse + dv);
      else a.vitesse = max(vDesiree, a.vitesse - dv);
      vMot += sensCiel * a.vitesse;
      vCiel += a.vitesse;
    }
  } else {
    if (a.guideRestantUs > 0) {
      long dUs = (long)(dt * 1e6);
      if (dUs >= a.guideRestantUs) a.guideRestantUs = 0;
      else a.guideRestantUs -= dUs;
      double vg = a.guideSens * VITESSE_GUIDAGE_X * V_SID_PAS_S;   // dans le sens du moteur (w = +)
      vMot += vg;
      vCiel += sensCiel * vg;
    }
  }

  a.accumFrac += vMot * dt;
  long nb = (long)trunc(a.accumFrac);
  if (nb != 0) {
    int sens = (nb > 0) ? 1 : -1;
    long n = min(labs(nb), 20L);
    for (long i = 0; i < n; i++) impulsion(a, sens);
    a.accumFrac -= sens * (double)n;
  }
  // Les coordonnées ciel n'évoluent que par le déplacement céleste net (ou la dérive si suivi coupé)
  a.pos += vCiel * dt;
}

// ---------- conversions LX200 ----------

double norm24(double h) {
  while (h < 0.0) h += 24.0;
  while (h >= 24.0) h -= 24.0;
  return h;
}

double raMecaCouranteH() { return norm24(axeRa.pos / PAS_PAR_H); }
double decMecaCouranteDeg() { return axeDec.pos / PAS_PAR_DEG; }
char coteCourant() { return modele::coteDe(decMecaCouranteDeg()); }
int sensDec() { return coteCourant() == 'E' ? -1 : 1; }   // côté est, le moteur DEC tourne à l'envers du ciel
double raCouranteH() { return modele::raCielH(raMecaCouranteH(), coteCourant()); }
double decCouranteDeg() { return constrain(modele::decCielDeg(decMecaCouranteDeg()), -90.0, 90.0); }

bool heureConnue() { return heureRecue && lonRecue; }

void recalerHorloge() {
  // Avance l'heure locale du temps écoulé depuis le dernier réglage, puis repart de maintenant.
  unsigned long m = millis();
  if (ms0 != 0) heureLocaleH += (m - ms0) / 3600000.0;
  ms0 = m;
  jd0 = modele::jourJulien(dateAn, dateMois, dateJour, heureLocaleH + decalageTuH);
}

double tslH() {
  double jd = jd0 + (millis() - ms0) / 86400000.0;
  return modele::tempsSideralLocalH(jd, lonEstDeg);
}

void formatHMS(double h, char *out, size_t n) {
  h = norm24(h);
  long tot = (long)llround(h * 3600.0);
  if (tot >= 86400) tot -= 86400;
  int hh = tot / 3600, mm = (tot % 3600) / 60, ss = tot % 60;
  snprintf(out, n, "%02d:%02d:%02d", hh, mm, ss);
}

void formatDMS(double deg, char *out, size_t n) {
  char sgn = (deg >= 0) ? '+' : '-';
  long tot = (long)llround(fabs(deg) * 3600.0);
  int dd = tot / 3600, mm = (tot % 3600) / 60, ss = tot % 60;
  snprintf(out, n, "%c%02d*%02d:%02d", sgn, dd, mm, ss);
}

bool parseHMS(const String &s, double &h) {
  int hh = 0, mm = 0; float ss = 0;
  if (sscanf(s.c_str(), "%d:%d:%f", &hh, &mm, &ss) < 2) return false;
  h = norm24(hh + mm / 60.0 + ss / 3600.0);
  return true;
}

bool parseDMS(const String &s, double &deg) {
  char sgn = '+';
  int dd = 0, mm = 0, ss = 0;
  int p = 0;
  while (p < (int)s.length() && s[p] == ' ') p++;
  if (p < (int)s.length() && (s[p] == '+' || s[p] == '-')) { sgn = s[p]; p++; }
  if (sscanf(s.c_str() + p, "%d*%d:%d", &dd, &mm, &ss) < 2 &&
      sscanf(s.c_str() + p, "%d:%d:%d", &dd, &mm, &ss) < 2) return false;
  deg = (dd + mm / 60.0 + ss / 3600.0) * (sgn == '-' ? -1.0 : 1.0);
  return true;
}

// ---------- protocole série LX200 + extensions Graviton ----------

void traiter(const String &c) {
  if (c.length() == 0) return;
  char buf[40];

  if (c == "GR") {
    formatHMS(raCouranteH(), buf, sizeof(buf));
    Serial.print(buf); Serial.print('#');
  } else if (c == "GD") {
    formatDMS(decCouranteDeg(), buf, sizeof(buf));
    Serial.print(buf); Serial.print('#');
  } else if (c == "GVP") {
    Serial.print("Graviton-EQ5#");
  } else if (c == "GVN") {
    Serial.print("0.3.5#");
  } else if (c == "Gm") {
    Serial.print(coteCourant()); Serial.print('#');
  } else if (c == "hF") {
    // La monture est en position de départ : contrepoids en bas, tube vers le pôle.
    if (heureConnue()) {
      axeRa.enGoto = axeDec.enGoto = false;
      axeRa.vitesse = axeDec.vitesse = 0;
      axeRa.pos = modele::raMecaDepartH(tslH()) * PAS_PAR_H;
      axeDec.pos = modele::DEC_MECA_DEPART * PAS_PAR_DEG;
      axeRa.accumFrac = axeDec.accumFrac = 0;
      parquee = false;
    }
  } else if (c == "hP") {
    // Retour à la position de départ, puis suivi coupé.
    if (heureConnue()) {
      double tsl = tslH();
      double dh = modele::deplacementRaH(tsl, raMecaCouranteH(), modele::raMecaDepartH(tsl));
      axeRa.cible = axeRa.pos + dh * PAS_PAR_H;
      axeDec.cible = modele::DEC_MECA_DEPART * PAS_PAR_DEG;
      axeRa.enGoto = axeDec.enGoto = true;
      parcage = true;
    }
    Serial.print(heureConnue() ? "1" : "0");   // comme OnStep
  } else if (c == "hR") {
    parquee = false;
    modeSuivi = SUIVI_SIDERAL;
  } else if (c.startsWith("SG")) {
    float h = 0.0f;
    bool ok = sscanf(c.c_str() + 2, "%f", &h) == 1 && fabs(h) <= 14.0f;
    if (ok) { decalageTuH = h; if (heureRecue) recalerHorloge(); }
    Serial.print(ok ? "1" : "0");
  } else if (c.startsWith("SL")) {
    double h;
    bool ok = parseHMS(c.substring(2), h);
    if (ok) { heureLocaleH = h; ms0 = 0; heureRecue = true; recalerHorloge(); }
    Serial.print(ok ? "1" : "0");
  } else if (c.startsWith("SC")) {
    int mm = 0, jj = 0, aa = 0;
    bool ok = sscanf(c.c_str() + 2, "%d/%d/%d", &mm, &jj, &aa) == 3 && mm >= 1 && mm <= 12 && jj >= 1 && jj <= 31;
    if (ok) {
      if (heureRecue) recalerHorloge();          // fige l'heure courante avant de changer de jour
      dateMois = mm; dateJour = jj; dateAn = aa < 100 ? 2000 + aa : aa;
      if (heureRecue) { ms0 = millis(); jd0 = modele::jourJulien(dateAn, dateMois, dateJour, heureLocaleH + decalageTuH); }
    }
    Serial.print(ok ? "1" : "0");
  } else if (c.startsWith("Sg")) {
    double d;
    bool ok = parseDMS(c.substring(2), d);       // LX200 : longitude positive vers l'ouest
    if (ok) {
      lonEstDeg = -d;
      while (lonEstDeg <= -180.0) lonEstDeg += 360.0;
      while (lonEstDeg > 180.0) lonEstDeg -= 360.0;
      lonRecue = true;
    }
    Serial.print(ok ? "1" : "0");
  } else if (c.startsWith("St")) {
    double d;
    bool ok = parseDMS(c.substring(2), d) && fabs(d) <= 90.0;
    if (ok) latDeg = d;
    Serial.print(ok ? "1" : "0");
  } else if (c.startsWith("Sr")) {
    double h;
    bool ok = parseHMS(c.substring(2), h);
    if (ok) raCibleH = h;
    Serial.print(ok ? "1" : "0");
  } else if (c.startsWith("Sd")) {
    double d;
    bool ok = parseDMS(c.substring(2), d);
    if (ok) decCibleDeg = constrain(d, -90.0, 90.0);
    Serial.print(ok ? "1" : "0");
  } else if (c == "CM") {
    // La synchronisation garde le côté du pilier actuel.
    char cote = coteCourant();
    axeRa.enGoto = axeDec.enGoto = false;
    axeRa.vitesse = axeDec.vitesse = 0;
    axeRa.pos = modele::raMecaH(raCibleH, cote) * PAS_PAR_H;
    axeDec.pos = modele::decMecaDeg(decCibleDeg, cote) * PAS_PAR_DEG;
    axeRa.accumFrac = axeDec.accumFrac = 0;
    Serial.print("Synced#");
  } else if (c == "MS") {
    char cote = coteCourant();
    double dh;
    if (heureConnue()) {
      // Côté où le contrepoids reste en bas (retournement au méridien), et chemin de l'axe AD
      // qui ne fait jamais passer le contrepoids par le haut.
      double tsl = tslH();
      cote = modele::coteVoulu(cote, modele::angleHoraireH(tsl, raCibleH), HYSTERESIS_MERIDIEN_H);
      dh = modele::deplacementRaH(tsl, raMecaCouranteH(), modele::raMecaH(raCibleH, cote));
    } else {
      dh = modele::raMecaH(raCibleH, cote) - raMecaCouranteH();
      while (dh > 12.0) dh -= 24.0;
      while (dh < -12.0) dh += 24.0;
    }
    axeRa.cible = axeRa.pos + dh * PAS_PAR_H;
    axeDec.cible = modele::decMecaDeg(decCibleDeg, cote) * PAS_PAR_DEG;
    axeRa.enGoto = axeDec.enGoto = true;
    butee = false;
    parcage = parquee = false;
    Serial.print("0");
  } else if (c == "Q") {
    axeRa.enGoto = axeDec.enGoto = false;
    axeRa.vitesse = axeDec.vitesse = 0;
    manuelRa = manuelDec = 0;
    axeRa.guideRestantUs = axeDec.guideRestantUs = 0;
  } else if (c == "D") {
    Serial.print((axeRa.enGoto || axeDec.enGoto) ? "|#" : "#");
  } else if (c.startsWith("Mg") && c.length() >= 4) {
    char dir = c[2];
    long ms = c.substring(3).toInt();
    ms = constrain(ms, 0L, 10000L);
    if (dir == 'e')      { axeRa.guideSens  = -1; axeRa.guideRestantUs  = ms * 1000L; }
    else if (dir == 'w') { axeRa.guideSens  =  1; axeRa.guideRestantUs  = ms * 1000L; }
    else if (dir == 'n') { axeDec.guideSens =  sensDec(); axeDec.guideRestantUs = ms * 1000L; }
    else if (dir == 's') { axeDec.guideSens = -sensDec(); axeDec.guideRestantUs = ms * 1000L; }
  } else if (c == "Mn") { manuelDec =  sensDec(); dernierManuelMs = millis();
  } else if (c == "Ms") { manuelDec = -sensDec(); dernierManuelMs = millis();
  } else if (c == "Me") { manuelRa  = -1; dernierManuelMs = millis();
  } else if (c == "Mw") { manuelRa  =  1; dernierManuelMs = millis();
  } else if (c.startsWith("hW")) {
    hommeMortMs = (unsigned long)constrain(c.substring(2).toInt(), 0L, 10000L);
    Serial.print("1");
  } else if (c == "Qn" || c == "Qs") { manuelDec = 0;
  } else if (c == "Qe" || c == "Qw") { manuelRa  = 0;
  } else if (c == "RG") { vitesseManuelMult = 1;
  } else if (c == "RC") { vitesseManuelMult = 16;
  } else if (c == "RM") { vitesseManuelMult = min(64, (int)vitesseMaxSid);
  } else if (c == "RS") { vitesseManuelMult = (int)vitesseMaxSid;   // plafonné par :XV / config.h
  } else if (c == "XV") {   // lecture de la vitesse max : 064#
    snprintf(buf, sizeof(buf), "%03d#", (int)vitesseMaxSid);
    Serial.print(buf);
  } else if (c.startsWith("XV")) {   // :XV128# = vitesse max 128× (essais) ; borné à 1..360
    vitesseMaxSid = constrain(c.substring(2).toInt(), 1L, 360L);
    if (vitesseManuelMult > (int)vitesseMaxSid) vitesseManuelMult = (int)vitesseMaxSid;
    Serial.print("1");
  } else if (c == "TQ") { modeSuivi = SUIVI_SIDERAL; butee = parquee = false; Serial.print("1");
  } else if (c == "TL") { modeSuivi = SUIVI_LUNAIRE; butee = parquee = false; Serial.print("1");
  } else if (c == "Td") { modeSuivi = SUIVI_ARRET;   Serial.print("1");
  } else if (c.startsWith("Tc")) {
    float cra = 0.0f, cdec = 0.0f;
    if (sscanf(c.c_str() + 2, "%f,%f", &cra, &cdec) >= 1) {
      compRaArcsecS  = constrain((double)cra,  -20.0, 20.0);
      compDecArcsecS = constrain((double)cdec, -20.0, 20.0);
      Serial.print("1");
    } else {
      Serial.print("0");
    }
  } else if (c == "GS") {
    // suivi,goto,ra_h,dec_deg,pas_ra,pas_dec,côté,butée,parquée (les trois derniers depuis la v0.3)
    char ligne[80];
    snprintf(ligne, sizeof(ligne), "%d,%d,%.5f,%.5f,%ld,%ld,%c,%d,%d#",
             (int)modeSuivi, (axeRa.enGoto || axeDec.enGoto) ? 1 : 0,
             raCouranteH(), decCouranteDeg(), (long)llround(axeRa.pos), (long)llround(axeDec.pos),
             coteCourant(), butee ? 1 : 0, parquee ? 1 : 0);
    Serial.print(ligne);
#ifdef AVEC_TMC_UART
  } else if (c == "GT") {
    tmcConfigurerBB(PIN_TMC_RX, PIN_TMC_TX, TMC_ADDR_RA,  MICROPAS, COURANT_SUIVI_MA, COURANT_MAINTIEN_MA, RSENSE_OHM);
    tmcConfigurerBB(PIN_TMC_RX, PIN_TMC_TX, TMC_ADDR_DEC, MICROPAS, COURANT_SUIVI_MA, COURANT_MAINTIEN_MA, RSENSE_OHM);
    uint32_t ioRa = 0, ioDec = 0;
    bool okRa  = tmcLireBB(PIN_TMC_RX, PIN_TMC_TX, TMC_ADDR_RA,  0x06, ioRa);
    bool okDec = tmcLireBB(PIN_TMC_RX, PIN_TMC_TX, TMC_ADDR_DEC, 0x06, ioDec);
    char diag[80];
    snprintf(diag, sizeof(diag), "RA:%s(v=%02lX) DEC:%s(v=%02lX)#",
             okRa ? "OK" : "NO", (unsigned long)((ioRa >> 24) & 0xFF),
             okDec ? "OK" : "NO", (unsigned long)((ioDec >> 24) & 0xFF));
    Serial.print(diag);
#endif
  }
}

void lireSerie() {
  while (Serial.available()) {
    char ch = Serial.read();
    if ((uint8_t)ch == 0x06) { Serial.print("P"); continue; }
    if (ch == ':' && !enTrame) { enTrame = true; cmd = ""; }
    else if (ch == '#') { if (enTrame) traiter(cmd); cmd = ""; enTrame = false; }
    else if (enTrame && cmd.length() < 32) cmd += ch;
  }
}

void setup() {
  Serial.begin(9600);
  pinMode(PIN_RA_STEP, OUTPUT);
  pinMode(PIN_RA_DIR, OUTPUT);
  pinMode(PIN_DEC_STEP, OUTPUT);
  pinMode(PIN_DEC_DIR, OUTPUT);
  pinMode(4, OUTPUT);
  digitalWrite(4, LOW);
  pinMode(PIN_EN, OUTPUT);
  digitalWrite(PIN_EN, LOW);   // active les drivers (GPIO 5 = 0,0 V)

#ifndef AVEC_TMC_UART
  // Fournit +3,3 V continu sur GPIO 6 et GPIO 7 vers MS2 des 2 TMC2209 (= micropas 1/64 -> 1/256)
  pinMode(PIN_MS2_A, OUTPUT);
  digitalWrite(PIN_MS2_A, HIGH);
  pinMode(PIN_MS2_B, OUTPUT);
  digitalWrite(PIN_MS2_B, HIGH);
#endif

#ifdef AVEC_TMC_UART
  delay(50);
  tmcConfigurerBB(PIN_TMC_RX, PIN_TMC_TX, TMC_ADDR_RA,  MICROPAS, COURANT_SUIVI_MA, COURANT_MAINTIEN_MA, RSENSE_OHM);
  tmcConfigurerBB(PIN_TMC_RX, PIN_TMC_TX, TMC_ADDR_DEC, MICROPAS, COURANT_SUIVI_MA, COURANT_MAINTIEN_MA, RSENSE_OHM);
#endif

  axeRa.dernierUs = axeDec.dernierUs = micros();
}

void loop() {
  lireSerie();

  unsigned long maintenant = micros();
  double dt = (maintenant - axeRa.dernierUs) * 1e-6;
  if (dt <= 0.0) return;
  if (dt > 0.05) dt = 0.05;
  axeRa.dernierUs = maintenant;

  double vSuivi = 0.0;
  if (modeSuivi == SUIVI_SIDERAL) vSuivi = V_SID_PAS_S;
  else if (modeSuivi == SUIVI_LUNAIRE) vSuivi = V_SID_PAS_S * 0.9659;

  if (parcage && !axeRa.enGoto && !axeDec.enGoto) {
    parcage = false;
    parquee = true;
    modeSuivi = SUIVI_ARRET;
  }

  // Butée du méridien : le tube ne doit pas continuer vers le trépied si le PC ne retourne pas.
  if (heureConnue() && modeSuivi != SUIVI_ARRET && !axeRa.enGoto && millis() - dernierControleMs > 1000) {
    dernierControleMs = millis();
    if (modele::auDelaLimite(tslH(), raMecaCouranteH(), LIMITE_MERIDIEN_H)) {
      modeSuivi = SUIVI_ARRET;
      butee = true;
    }
  }

  double compRaPas  = (modeSuivi != SUIVI_ARRET) ? compRaArcsecS  * PAS_PAR_ARCSEC : 0.0;
  double compDecPas = (modeSuivi != SUIVI_ARRET) ? compDecArcsecS * PAS_PAR_ARCSEC * sensDec() : 0.0;
  if (hommeMortMs && (manuelRa || manuelDec) && millis() - dernierManuelMs > hommeMortMs) {
    manuelRa = manuelDec = 0;     // plus de nouvelles du logiciel : on s'arrête
  }
  double vManRa  = manuelRa  * vitesseManuelMult * V_SID_PAS_S;
  double vManDec = manuelDec * vitesseManuelMult * V_SID_PAS_S;

  // Un déplacement manuel en Déc s'arrête au pôle : le franchir ferait changer le tube de côté du
  // pilier, et le même bouton tournerait alors le moteur dans l'autre sens à l'appui suivant.
  // Passer de l'autre côté reste le travail des GOTO (retournement au méridien).
  bool auPole = false;
  if (manuelDec != 0 && !axeDec.enGoto) {
    double polePas = 90.0 * PAS_PAR_DEG;
    double avant = axeDec.pos - polePas;
    double apres = avant + vManDec * dt;
    bool dejaAuPole = fabs(avant) < 0.5;
    if ((dejaAuPole && apres > 0.0) || (!dejaAuPole && avant * apres <= 0.0)) {
      vManDec = dejaAuPole ? 0.0 : -avant / dt;   // finit pile au pôle sur ce pas de temps
      manuelDec = 0;
      auPole = true;
    }
  }
  // Raquette : « ouest » tourne le moteur AD dans le sens du suivi (+), l'AD visée diminue.
  double vCielRa = -vManRa + (modeSuivi == SUIVI_ARRET ? V_SID_PAS_S : 0.0);

  majAxe(axeRa,  dt, vSuivi + compRaPas + vManRa, vCielRa, -1);
  majAxe(axeDec, dt, compDecPas + vManDec, vManDec, 1);
  if (auPole) axeDec.pos = 90.0 * PAS_PAR_DEG;   // pile au pôle : reste côté ouest (Déc méca = 90°)
}
