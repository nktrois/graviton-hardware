#include "ecran.h"
#include "config.h"

#ifdef AVEC_ECRAN

#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

static Adafruit_SSD1306 oled(128, 64, &Wire, -1, 400000UL, 400000UL);
static bool present = false;
static bool allume = true;
static unsigned long derniereActivite = 0;
static unsigned long derniereImage = 0;

static bool envoiEnCours = false;
static uint16_t envoiOffset = 0;
static bool forcerRedessin = true;
static long dernierPos = -1;
static bool dernierMvt = false;
static int dernierSens = 0;
static int dernierAnim = 0;
static bool dernierRapide = false;
static bool dernierPC = false;
static bool dernierAF = false;
static bool dernierRecal = false;

static void reglerContraste(uint8_t c) {
  oled.ssd1306_command(SSD1306_SETCONTRAST);
  oled.ssd1306_command(c);
}

// ---------- maille diamant ----------

static float atomes[18][3];
static int liaisons[16][2];
static int nbLiaisons = 0;

static void construireMaille() {
  const float base[18][3] = {
    {0,0,0},{1,0,0},{0,1,0},{0,0,1},{1,1,0},{1,0,1},{0,1,1},{1,1,1},
    {.5,.5,0},{.5,.5,1},{.5,0,.5},{.5,1,.5},{0,.5,.5},{1,.5,.5},
    {.25,.25,.25},{.25,.75,.75},{.75,.25,.75},{.75,.75,.25}
  };
  for (int i = 0; i < 18; i++)
    for (int k = 0; k < 3; k++) atomes[i][k] = base[i][k] - 0.5f;
  nbLiaisons = 0;
  for (int i = 14; i < 18; i++)
    for (int j = 0; j < 14; j++) {
      float d = 0;
      for (int k = 0; k < 3; k++) d += sq(atomes[i][k] - atomes[j][k]);
      if (fabsf(sqrtf(d) - 0.4330f) < 0.01f && nbLiaisons < 16) {
        liaisons[nbLiaisons][0] = i;
        liaisons[nbLiaisons][1] = j;
        nbLiaisons++;
      }
    }
}

struct Projete { int16_t x, y; float echelle; bool visible; };

static Projete projeter(const float p[3], float lacet, float tangage, float distance, float cx, float cy) {
  float cl = cosf(lacet), sl = sinf(lacet), ct = cosf(tangage), st = sinf(tangage);
  float x = p[0] * cl + p[2] * sl;
  float z = -p[0] * sl + p[2] * cl;
  float y = p[1] * ct - z * st;
  float zr = p[1] * st + z * ct;
  float d = distance - zr;
  Projete r;
  r.visible = d > 0.3f;
  r.echelle = r.visible ? 58.0f / d : 0;
  r.x = (int16_t)(cx + x * r.echelle);
  r.y = (int16_t)(cy - y * r.echelle);
  return r;
}

static void dessinerMaille(float lacet, float distance, float cy, float densite) {
  const float tangage = 0.42f;
  Projete pr[18];
  for (int i = 0; i < 18; i++) pr[i] = projeter(atomes[i], lacet, tangage, distance, 64, cy);
  for (int b = 0; b < nbLiaisons; b++) {
    if ((b * 37 % 100) / 100.0f > densite) continue;
    Projete a = pr[liaisons[b][0]], c = pr[liaisons[b][1]];
    if (a.visible && c.visible) oled.drawLine(a.x, a.y, c.x, c.y, SSD1306_WHITE);
  }
  for (int i = 0; i < 18; i++) {
    if (!pr[i].visible || (i * 53 % 100) / 100.0f > densite) continue;
    int r = constrain((int)(pr[i].echelle * 0.07f), 1, 4);
    if (i >= 14) oled.fillCircle(pr[i].x, pr[i].y, r, SSD1306_WHITE);
    else oled.drawCircle(pr[i].x, pr[i].y, r, SSD1306_WHITE);
  }
  for (int o = 0; o < 3; o++) {
    float angle = o * PI / 3 + 0.3f;
    for (int s = 0; s < 40; s++) {
      if (((s + o * 7) * 29 % 100) / 100.0f > densite) continue;
      float a = s * TWO_PI / 40;
      float p[3] = {cosf(a) * 0.95f, sinf(a) * 0.95f * cosf(angle), sinf(a) * 0.95f * sinf(angle)};
      Projete q = projeter(p, lacet * 0.6f, tangage, distance, 64, cy);
      if (q.visible) oled.drawPixel(q.x, q.y, SSD1306_WHITE);
    }
  }
}

// ---------- décor rétro ----------

static void dessinerGrille(float t) {
  const int horizon = 46;
  oled.drawFastHLine(0, horizon, 128, SSD1306_WHITE);
  for (int i = -6; i <= 6; i++) oled.drawLine(64 + i * 6, horizon, 64 + i * 34, 64, SSD1306_WHITE);
  float defile = fmodf(t * 1.6f, 1.0f);
  for (int k = 0; k < 5; k++) {
    float u = (k + defile) / 5.0f;
    int y = horizon + (int)(u * u * (64 - horizon));
    if (y > horizon && y < 64) oled.drawFastHLine(0, y, 128, SSD1306_WHITE);
  }
}

static void dessinerSoleil(int cx, int cy, int r) {
  for (int y = -r; y <= 0; y++) {
    if (y < -r / 3 && ((-y) % 4) == 3) continue;
    int w = (int)sqrtf((float)(r * r - y * y));
    oled.drawFastHLine(cx - w, cy + y, 2 * w, SSD1306_WHITE);
  }
}

static void signature() {
  oled.setTextSize(1);
  oled.setCursor(114, 56);
  oled.print("HL");
}

static float lisser(float a) { a = constrain(a, 0.0f, 1.0f); return a * a * (3 - 2 * a); }

// ---------- API ----------

bool ecranDebut() {
  Wire.begin(PIN_SDA, PIN_SCL);
  present = oled.begin(SSD1306_SWITCHCAPVCC, ECRAN_ADRESSE);
  if (!present) return false;
  Wire.setClock(400000);
  reglerContraste(ECRAN_CONTRASTE);
  oled.setTextColor(SSD1306_WHITE);
  oled.setTextWrap(false);
  oled.clearDisplay();
  oled.display();
  construireMaille();
  derniereActivite = millis();
  forcerRedessin = true;
  return true;
}

void ecranDemarrage() {
  if (!present) return;
  const char* nom = "GRAVITON";
  const unsigned long duree = 5200;
  unsigned long debut = millis();
  while (millis() - debut < duree) {
    float t = (millis() - debut) / 1000.0f;
    oled.clearDisplay();

    float arrivee = lisser(t / 2.6f);
    float depart = lisser((t - 2.6f) / 0.9f);
    float distance = 9.0f - 6.2f * arrivee - 2.2f * depart;
    dessinerMaille(-0.7f + t * 1.25f, distance, 24, 1.0f - depart);

    if (t > 2.9f) {
      float a = lisser((t - 2.9f) / 0.8f);
      dessinerSoleil(64, 46, (int)(4 + 12 * a));
      int lettres = constrain((int)((t - 3.0f) / 0.08f), 0, 8);
      oled.fillRect(16, 12, 96, 20, SSD1306_BLACK);
      oled.setTextSize(2);
      oled.setCursor(16, 14);
      for (int i = 0; i < lettres; i++) oled.print(nom[i]);
      if (lettres < 8 && ((millis() / 90) % 2)) oled.fillRect(16 + lettres * 12, 14, 10, 14, SSD1306_WHITE);
    }
    dessinerGrille(t);
    if (t > 3.8f) signature();
    oled.display();
  }
  for (int c = ECRAN_CONTRASTE; c >= 0; c -= 8) {
    reglerContraste(c);
    delay(18);
  }
  oled.clearDisplay();
  oled.display();
  reglerContraste(ECRAN_CONTRASTE);
  derniereActivite = millis();
  forcerRedessin = true;
}

void ecranReveil() {
  derniereActivite = millis();
  if (present && !allume) {
    oled.ssd1306_command(SSD1306_DISPLAYON);
    allume = true;
    forcerRedessin = true;
  }
}

void ecranMaj(const EtatEcran& e) {
  if (!present) return;
  if (e.enMouvement) derniereActivite = millis();
  if (ECRAN_VEILLE_MS > 0 && allume && millis() - derniereActivite > ECRAN_VEILLE_MS) {
    oled.ssd1306_command(SSD1306_DISPLAYOFF);
    allume = false;
    envoiEnCours = false;
  }
  if (!allume) return;

  // Transfert I2C non-bloquant par tranches de 32 octets (< 0,8 ms) pour ne jamais gêner les pas moteur
  if (envoiEnCours) {
    Wire.beginTransmission(ECRAN_ADRESSE);
    Wire.write((uint8_t)0x40);
    Wire.write(oled.getBuffer() + envoiOffset, 32);
    Wire.endTransmission();
    envoiOffset += 32;
    if (envoiOffset >= 1024) envoiEnCours = false;
    return;
  }

  int anim = e.enMouvement ? (int)((millis() / 120) % 3) : 0;
  bool modifie = forcerRedessin
    || e.position != dernierPos
    || e.enMouvement != dernierMvt
    || e.sens != dernierSens
    || anim != dernierAnim
    || e.rapide != dernierRapide
    || e.liaisonPC != dernierPC
    || e.autofocus != dernierAF
    || e.recalage != dernierRecal;

  if (!modifie || millis() - derniereImage < 80) return;

  derniereImage = millis();
  forcerRedessin = false;
  dernierPos = e.position;
  dernierMvt = e.enMouvement;
  dernierSens = e.sens;
  dernierAnim = anim;
  dernierRapide = e.rapide;
  dernierPC = e.liaisonPC;
  dernierAF = e.autofocus;
  dernierRecal = e.recalage;

  oled.clearDisplay();
  oled.setTextSize(1);
  oled.setCursor(0, 0);
  oled.print("GRAVITON");
  oled.setCursor(98, 0);
  oled.print(e.rapide ? "FAST" : "LENT");
  oled.drawFastHLine(0, 10, 128, SSD1306_WHITE);

  char buf[8];
  snprintf(buf, sizeof(buf), "%ld", e.position);
  oled.setTextSize(3);
  int largeur = strlen(buf) * 18 - 3;
  oled.setCursor((128 - largeur) / 2, 17);
  oled.print(buf);

  int y = 45;
  if (e.enMouvement) {
    for (int i = 0; i < 3; i++) {
      int x = e.sens > 0 ? 54 + i * 8 : 74 - i * 8;
      if (i <= anim) {
        if (e.sens > 0) oled.fillTriangle(x, y - 3, x, y + 3, x + 5, y, SSD1306_WHITE);
        else oled.fillTriangle(x, y - 3, x, y + 3, x - 5, y, SSD1306_WHITE);
      }
    }
  } else {
    oled.setTextSize(1);
    oled.setCursor(43, y - 3);
    oled.print("arret");
  }

  int barre = (int)(124L * constrain(e.position, 0L, e.positionMax) / max(1L, e.positionMax));
  oled.drawRect(0, 52, 128, 4, SSD1306_WHITE);
  oled.fillRect(2, 53, barre, 2, SSD1306_WHITE);

  oled.setTextSize(1);
  oled.setCursor(0, 57);
  oled.print(e.liaisonPC ? "PC" : "--");
  if (e.recalage) {
    oled.setCursor(52, 57);
    oled.print("CAL 30000");
  } else if (e.autofocus) {
    oled.setCursor(52, 57);
    oled.print("AUTOFOCUS");
  }

  oled.ssd1306_command(SSD1306_PAGEADDR);
  oled.ssd1306_command(0);
  oled.ssd1306_command(7);
  oled.ssd1306_command(SSD1306_COLUMNADDR);
  oled.ssd1306_command(0);
  oled.ssd1306_command(127);
  envoiEnCours = true;
  envoiOffset = 0;
}

#else

bool ecranDebut() { return false; }
void ecranDemarrage() {}
void ecranMaj(const EtatEcran&) {}
void ecranReveil() {}

#endif
