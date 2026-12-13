#pragma once

// --- Broches ESP32 / ESP32-C6 (2 × DRV8825 en STEP/DIR, ou A4988 / TMC2209 UART) ---
const int PIN_RA_STEP  = 10;
const int PIN_RA_DIR   = 11;
const int PIN_DEC_STEP = 2;
const int PIN_DEC_DIR  = 3;
const int PIN_EN       = 5;     // actif à l'état bas (partagé AD + DEC, via bouton STOP + pull-up 10 kΩ)
const int PIN_LED      = -1;    // LED d'état optionnelle

// Mode autonome TMC2209 (MS1=vide, MS2=HIGH via GPIO 6/7 -> 1/64 natif interpolé 1/256 StealthChop)
const int PIN_MS2_A    = 6;
const int PIN_MS2_B    = 7;
// #define AVEC_TMC_UART
const int PIN_TMC_RX   = 6;
const int PIN_TMC_TX   = 7;
const uint8_t TMC_ADDR_RA  = 0;
const uint8_t TMC_ADDR_DEC = 1;
const float RSENSE_OHM     = 0.11f;  // résistance de shunt typique des modules TMC2209

// --- Mécanique Sky-Watcher EQ5 en prise directe ---
const long   DENTS_ROUE        = 144;
const float  REDUCTION_EXTERNE = 1.0f;   // 1,0 en prise directe (ex: 3,0 si courroie 1:3 plus tard)
const long   PAS_MOTEUR        = 200;    // 1,8° = 200 pas/tour (400 pour un 0,9°)
const long   MICROPAS          = 64;     // 64 si MS2=3,3V ou TMC2209 UART (-> 1/256), 8 si MS1/MS2 vides
const bool   INVERSER_RA       = false;
const bool   INVERSER_DEC      = false;

// Courants moteur TMC2209 (en mA RMS — STEPPERONLINE 1,5 A crête -> 850–1000 mA RMS en suivi)
const int COURANT_MAINTIEN_MA  = 500;
const int COURANT_SUIVI_MA     = 900;

// --- Vitesses et guidage ---
const double JOUR_SIDERAL_S    = 86164.0905;
// Vitesse maximale, en multiple du sidéral, pour les GOTO, le parc et la raquette. Essai à vide :
// à 360× l'axe DEC perd des pas (parc décalé), à 64× il suit. À revoir avec le tube et les contrepoids.
const double VITESSE_MAX_SIDERAL = 64.0;   // valeur au démarrage ; :XV<n># la change en direct pour les essais
const double VITESSE_GOTO_DEG_S  = VITESSE_MAX_SIDERAL * 360.0 / 86164.0905;   // 64× = 0,267 °/s
const double ACCEL_GOTO_DEG_S2   = 0.3;   // ~0,9 s pour atteindre la vitesse GOTO
const double VITESSE_GUIDAGE_X  = 0.5;    // 0,5× vitesse sidérale pendant les impulsions Mg

// --- Méridien (actif une fois l'heure et la longitude reçues par :SC/:SL/:SG/:Sg) ---
const double LIMITE_MERIDIEN_H     = 0.25;  // le suivi s'arrête 15 min après le méridien côté ouest
const double HYSTERESIS_MERIDIEN_H = 0.05;  // un GOTO ne retourne le tube qu'à 3 min passé le méridien
