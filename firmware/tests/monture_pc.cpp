// Firmware de la monture compilé pour PC (port série sur stdin/stdout), pour les essais sans carte :
//   g++ -std=c++17 -O2 -o monture_pc firmware/tests/monture_pc.cpp
#include "arduino_pc.h"
#include "../monture/monture.ino"

// Avec GRAVITON_COMPTER_PAS=1, les pas moteur réels (signés par DIR) s'écrivent sur stderr toutes les
// 50 ms : « PAS <AD> <DEC> ».
int main() {
  g_broche_dir[PIN_RA_STEP] = PIN_RA_DIR;
  g_broche_dir[PIN_DEC_STEP] = PIN_DEC_DIR;
  const bool compter = std::getenv("GRAVITON_COMPTER_PAS") != nullptr;
  auto dernier = std::chrono::steady_clock::now();
  setup();
  for (;;) {
    loop();
    if (compter && std::chrono::steady_clock::now() - dernier > std::chrono::milliseconds(50)) {
      dernier = std::chrono::steady_clock::now();
      fprintf(stderr, "PAS %ld %ld\n", g_pas_signes[PIN_RA_STEP], g_pas_signes[PIN_DEC_STEP]);
      fflush(stderr);
    }
    std::this_thread::sleep_for(std::chrono::microseconds(50));
  }
}
