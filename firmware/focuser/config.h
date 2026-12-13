#pragma once

// Moteur : décommente UNE seule ligne.
#define MOTEUR_ULN2003      // 28BYJ-48 + carte ULN2003
// #define MOTEUR_STEPDIR   // NEMA + driver STEP/DIR (TMC2209, DRV8825, A4988)

// ULN2003 : IN1, IN2, IN3, IN4
const int PIN_IN[4] = {19, 18, 5, 20};
const bool DEMI_PAS_DEFAUT = false; // false = pas complet 2 bobines (couple max, 2048 pas/tour)

// STEP/DIR
const int PIN_STEP = 26;
const int PIN_DIR  = 27;
const int PIN_EN   = 25;        // actif à l'état bas sur la plupart des drivers
const bool INVERSER_DIR = false;

// Commande manuelle : décommente UNE seule ligne.
#define COMMANDE_ENCODEUR   // molette EC11 (rotation + clic FAST)
// #define COMMANDE_BOUTONS // boîtier à boutons IN / OUT / FAST

// Encodeur rotatif EC11
const int PIN_ENC_A = 4;
const int PIN_ENC_B = 6;
const long PAS_CRAN_LENT   = 5;
const long PAS_CRAN_RAPIDE = 40;
const int IMPULSIONS_PAR_CRAN = 4;   // 4 pour la plupart des EC11 (2 si demi-pas)

// Boîtier de commande : boutons vers la masse
const int PIN_BTN_IN     = 32;
const int PIN_BTN_OUT    = 33;
const int PIN_BTN_RAPIDE = 7;    // FAST : clic de l'encodeur (ou bouton)
const int PIN_LED_RAPIDE = 23;   // LED FAST, allumée en rapide
const int PIN_BTN_AF     = 12;   // AUTOFOCUS (câblé, pas encore utilisé)
const int PIN_LED_AF     = 8;
const int PIN_LED        = -1;   // LED intégrée (-1 si inutilisée)

// Vitesses en pas par seconde
const float VITESSE_LENTE  = 80;
const float VITESSE_RAPIDE = 220;
const float VITESSE_GOTO   = 200;
const float ACCELERATION   = 500;   // pas/s²

// Course autorisée (le protocole Moonlite s'arrête à 65535)
const long POSITION_MAX = 60000;

// Jeu mécanique : les mouvements vers l'intérieur dépassent de ce nombre
// de pas puis reviennent, pour toujours arriver dans le même sens.
const long JEU = 0;

// Appui bref sur un bouton : déplacement fixe
const long PAS_APPUI_BREF = 10;
const unsigned long DUREE_APPUI_BREF_MS = 250;

// Couper le courant du moteur après ce délai d'inactivité (0 = jamais)
const unsigned long COUPURE_MOTEUR_MS = 2000;

// Écran OLED 0,96" I2C (SSD1306, 128 × 64). Commenter la ligne pour s'en passer.
#define AVEC_ECRAN
const int PIN_SDA = 21;
const int PIN_SCL = 22;
const uint8_t ECRAN_ADRESSE = 0x3C;
const uint8_t ECRAN_CONTRASTE = 40;          // bas pour la nuit (0 à 255)
const unsigned long ECRAN_VEILLE_MS = 30000; // éteint après 30 s sans action (0 = jamais)
