#pragma once

#include <Arduino.h>

struct EtatEcran {
  long position;
  long positionMax;
  bool enMouvement;
  int sens;            // -1 vers l'intérieur, +1 vers l'extérieur, 0 à l'arrêt
  bool rapide;
  bool liaisonPC;
  bool autofocus;
  bool recalage;
};

bool ecranDebut();
void ecranDemarrage();
void ecranMaj(const EtatEcran& e);
void ecranReveil();
