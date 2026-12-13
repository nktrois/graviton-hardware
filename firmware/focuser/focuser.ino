#include <Preferences.h>
#include "config.h"
#include "bouton.h"
#include "ecran.h"

Preferences prefs;

long position = 0;
long cible = 0;
long cibleFinale = 0;
long cibleMoonlite = 0;
bool enCompensation = false;

float vitesse = 0;
float vitesseMax = VITESSE_GOTO;
unsigned long dernierPas = 0;
unsigned long dernierMouvement = 0;
bool moteurAlimente = false;
bool positionASauver = false;

int phase = DEMI_PAS_DEFAUT ? 0 : 1;
bool demiPas = DEMI_PAS_DEFAUT;

String commande;

bool rapide = false;
unsigned long derniereCommandePC = 0;
bool fastAvant = false;
bool fastLongFait = false;
unsigned long fastDepuis = 0;
unsigned long fastChangement = 0;
bool afAvant = false;
unsigned long afDepuis = 0;
unsigned long afTemoinJusqua = 0;
unsigned long recalageJusqua = 0;
bool demandeAF = false;

// ---------- moteur ----------

#ifdef MOTEUR_ULN2003
const uint8_t SEQ_DEMI[8][4] = {
  {1,0,0,0},{1,1,0,0},{0,1,0,0},{0,1,1,0},
  {0,0,1,0},{0,0,1,1},{0,0,0,1},{1,0,0,1}
};

void bobines(const uint8_t* etat) {
  for (int i = 0; i < 4; i++) digitalWrite(PIN_IN[i], etat[i]);
}

void alimenter(bool oui) {
  if (oui) {
    if (!demiPas && phase % 2 == 0) phase = (phase + 1) % 8;
    bobines(SEQ_DEMI[phase]);
  }
  else for (int i = 0; i < 4; i++) digitalWrite(PIN_IN[i], LOW);
  moteurAlimente = oui;
}

void faireUnPas(int sens) {
  if (!demiPas && phase % 2 == 0) phase = (phase + 1) % 8;
  int saut = demiPas ? 1 : 2;
  phase = (phase + sens * saut + 8) % 8;
  bobines(SEQ_DEMI[phase]);
}
#endif

#ifdef MOTEUR_STEPDIR
void alimenter(bool oui) {
  digitalWrite(PIN_EN, oui ? LOW : HIGH);
  moteurAlimente = oui;
}

void faireUnPas(int sens) {
  digitalWrite(PIN_DIR, (sens > 0) != INVERSER_DIR ? HIGH : LOW);
  delayMicroseconds(2);
  digitalWrite(PIN_STEP, HIGH);
  delayMicroseconds(3);
  digitalWrite(PIN_STEP, LOW);
}
#endif

bool enMouvement() {
  return position != cible || enCompensation;
}

void allerA(long p, float vmax) {
  p = constrain(p, 0L, POSITION_MAX);
  vitesseMax = vmax;
  if (JEU > 0 && p < position) {
    cibleFinale = p;
    cible = max(0L, p - JEU);
    enCompensation = true;
  } else {
    cible = p;
    enCompensation = false;
  }
}

void arreter() {
  cible = position;
  enCompensation = false;
  vitesse = 0;
}

void freiner(int sens) {
  long distance = (long)(vitesse * vitesse / (2.0 * ACCELERATION));
  long p = constrain(position + sens * distance, 0L, POSITION_MAX);
  enCompensation = false;
  if (sens < 0 && JEU > 0) {
    cibleFinale = p;
    cible = max(0L, p - JEU);
    enCompensation = true;
  } else {
    cible = p;
  }
}

void majMoteur() {
  unsigned long maintenant = micros();

  if (position == cible) {
    if (enCompensation) {
      cible = cibleFinale;
      enCompensation = false;
    } else {
      vitesse = 0;
      if (moteurAlimente && COUPURE_MOTEUR_MS > 0 && millis() - dernierMouvement > COUPURE_MOTEUR_MS) {
        alimenter(false);
      }
      return;
    }
  }

  if (!moteurAlimente) {
    alimenter(true);
    dernierPas = maintenant;
    vitesse = 0;
  }

  long reste = labs(cible - position);
  float vFreinage = sqrt(2.0 * ACCELERATION * reste);
  float vVoulue = min(vitesseMax, vFreinage);
  if (vitesse < 50) vitesse = 50;

  float intervalle = 1e6 / vitesse;
  if (maintenant - dernierPas < intervalle) return;

  float dt = min((maintenant - dernierPas) / 1e6f, 0.02f);
  dernierPas = maintenant;

  int sens = cible > position ? 1 : -1;
  faireUnPas(sens);
  position += sens;
  dernierMouvement = millis();
  positionASauver = true;

  if (vitesse < vVoulue) vitesse = min(vVoulue, vitesse + ACCELERATION * dt);
  else vitesse = max(vVoulue, vitesse - ACCELERATION * dt);
}

// ---------- sauvegarde ----------

void majSauvegarde() {
  if (positionASauver && !enMouvement() && millis() - dernierMouvement > 2000) {
    prefs.putLong("pos", position);
    positionASauver = false;
  }
}

// ---------- boîtier de commande ----------

#ifdef COMMANDE_BOUTONS
Bouton btnIn  = {PIN_BTN_IN, false, 0, false};
Bouton btnOut = {PIN_BTN_OUT, false, 0, false};

void majBouton(Bouton& b, int sens) {
  bool lu = digitalRead(b.pin) == LOW;
  unsigned long t = millis();
  float v = rapide ? VITESSE_RAPIDE : VITESSE_LENTE;

  if (lu) ecranReveil();
  if (lu && !b.appuye) {
    b.appuye = true;
    b.depuis = t;
    b.long_ = false;
  } else if (lu && b.appuye && !b.long_ && t - b.depuis > DUREE_APPUI_BREF_MS) {
    b.long_ = true;
    allerA(sens > 0 ? POSITION_MAX : 0, v);
  } else if (lu && b.long_) {
    vitesseMax = v;
  } else if (!lu && b.appuye) {
    b.appuye = false;
    if (b.long_) freiner(sens);
    else allerA(position + sens * PAS_APPUI_BREF, VITESSE_LENTE);
  }
}
#endif

#ifdef COMMANDE_ENCODEUR
static volatile uint8_t encEtat = 0;
static volatile int encAccum = 0;
static const DRAM_ATTR int8_t ENC_TABLE[16] = {
  0, -1, 1, 0,
  1, 0, 0, -1,
  -1, 0, 0, 1,
  0, 1, -1, 0
};

void IRAM_ATTR isrEncodeur() {
  uint8_t lu = (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
  encEtat = ((encEtat << 2) | lu) & 0x0F;
  encAccum += ENC_TABLE[encEtat];
}

void majEncodeur() {
  noInterrupts();
  int crans = encAccum / IMPULSIONS_PAR_CRAN;
  if (crans != 0) encAccum -= crans * IMPULSIONS_PAR_CRAN;
  interrupts();
  if (crans == 0) return;

  ecranReveil();
  long pas = rapide ? PAS_CRAN_RAPIDE : PAS_CRAN_LENT;
  float v = rapide ? VITESSE_RAPIDE : VITESSE_LENTE;
  long base = enMouvement() ? (enCompensation ? cibleFinale : cible) : position;
  allerA(base + crans * pas, v);
}
#endif

void majFast() {
  bool lu = digitalRead(PIN_BTN_RAPIDE) == LOW;
  unsigned long t = millis();
  if (t - fastChangement < 30) return;
  if (lu) ecranReveil();
  if (lu && !fastAvant) {
    fastDepuis = t;
    fastChangement = t;
    fastLongFait = false;
  } else if (lu && !fastLongFait && t - fastDepuis >= 2000) {
    arreter();
    position = cible = cibleMoonlite = POSITION_MAX / 2;
    positionASauver = true;
    dernierMouvement = t;
    recalageJusqua = t + 2000;
    fastLongFait = true;
  } else if (!lu && fastAvant) {
    fastChangement = t;
    if (!fastLongFait && t - fastDepuis >= 50) rapide = !rapide;
  }
  fastAvant = lu;
}

void majBoutonAF() {
  bool lu = digitalRead(PIN_BTN_AF) == LOW;
  unsigned long t = millis();
  if (lu) ecranReveil();
  if (lu && !afAvant && t - afDepuis > 50) {
    afTemoinJusqua = t + 3000;
    demandeAF = true;
    afDepuis = t;
  }
  if (lu != afAvant) afDepuis = t;
  afAvant = lu;
}

// ---------- protocole Moonlite (NINA, ASCOM, INDI) ----------

void repondre(const char* format, long valeur) {
  char buf[12];
  snprintf(buf, sizeof(buf), format, valeur);
  Serial.print(buf);
}

void traiter(const String& c) {
  if (c == "GP") repondre("%04lX#", position);
  else if (c == "GN") repondre("%04lX#", cibleMoonlite);
  else if (c == "GI") Serial.print(enMouvement() ? "01#" : "00#");
  else if (c == "GV") Serial.print("10#");
  else if (c == "GT") Serial.print("0000#");
  else if (c == "GC") Serial.print("00#");
  else if (c == "GD") Serial.print("02#");
  else if (c == "GH") Serial.print(demiPas ? "FF#" : "00#");
  else if (c == "GA") { Serial.print(demandeAF ? "01#" : "00#"); demandeAF = false; }
  else if (c == "FG") allerA(cibleMoonlite, VITESSE_GOTO);
  else if (c == "FQ") arreter();
  else if (c == "SF") demiPas = false;
  else if (c == "SH") demiPas = true;
  else if (c.startsWith("SN") && c.length() >= 6) {
    cibleMoonlite = constrain(strtol(c.substring(2, 6).c_str(), nullptr, 16), 0L, POSITION_MAX);
  }
  else if (c.startsWith("SP") && c.length() >= 6) {
    arreter();
    position = cible = cibleMoonlite = constrain(strtol(c.substring(2, 6).c_str(), nullptr, 16), 0L, POSITION_MAX);
    positionASauver = true;
    dernierMouvement = millis();
  }
}

void majSerie() {
  while (Serial.available()) {
    char ch = Serial.read();
    if (ch == ':') commande = "";
    else if (ch == '#') { traiter(commande); commande = ""; derniereCommandePC = millis(); }
    else if (commande.length() < 16) commande += ch;
  }
}

// ---------- programme ----------

void setup() {
  Serial.begin(9600);

#ifdef MOTEUR_ULN2003
  for (int i = 0; i < 4; i++) pinMode(PIN_IN[i], OUTPUT);
#endif
#ifdef MOTEUR_STEPDIR
  pinMode(PIN_STEP, OUTPUT);
  pinMode(PIN_DIR, OUTPUT);
  pinMode(PIN_EN, OUTPUT);
#endif
  alimenter(false);

#ifdef COMMANDE_BOUTONS
  pinMode(PIN_BTN_IN, INPUT_PULLUP);
  pinMode(PIN_BTN_OUT, INPUT_PULLUP);
#endif
#ifdef COMMANDE_ENCODEUR
  pinMode(PIN_ENC_A, INPUT_PULLUP);
  pinMode(PIN_ENC_B, INPUT_PULLUP);
  encEtat = (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), isrEncodeur, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), isrEncodeur, CHANGE);
#endif
  pinMode(PIN_BTN_RAPIDE, INPUT_PULLUP);
  pinMode(PIN_BTN_AF, INPUT_PULLUP);
  if (PIN_LED >= 0) pinMode(PIN_LED, OUTPUT);
  pinMode(PIN_LED_RAPIDE, OUTPUT);
  pinMode(PIN_LED_AF, OUTPUT);

  prefs.begin("graviton", false);
  position = cible = cibleMoonlite = prefs.getLong("pos", 0);

  if (ecranDebut()) ecranDemarrage();
}

void loop() {
  majSerie();
  majFast();
  majBoutonAF();
#ifdef COMMANDE_BOUTONS
  majBouton(btnIn, -1);
  majBouton(btnOut, 1);
#endif
#ifdef COMMANDE_ENCODEUR
  majEncodeur();
#endif
  majMoteur();
  majSauvegarde();
  bool afTemoin = afTemoinJusqua != 0 && (long)(afTemoinJusqua - millis()) > 0;
  bool recalTemoin = recalageJusqua != 0 && (long)(recalageJusqua - millis()) > 0;
  unsigned long tLed = millis();
  if (PIN_LED >= 0) digitalWrite(PIN_LED, (enMouvement() && (tLed % 250) < 125) ? HIGH : LOW);
  digitalWrite(PIN_LED_RAPIDE, rapide ? HIGH : LOW);
  digitalWrite(PIN_LED_AF, (afTemoin && (tLed % 300) < 150) ? HIGH : LOW);

  EtatEcran e;
  e.position = position;
  e.positionMax = POSITION_MAX;
  e.enMouvement = enMouvement();
  e.sens = !e.enMouvement ? 0 : (cible > position ? 1 : -1);
  e.rapide = rapide;
  e.liaisonPC = derniereCommandePC && millis() - derniereCommandePC < 5000;
  e.autofocus = afTemoin;
  e.recalage = recalTemoin;
  ecranMaj(e);
}
