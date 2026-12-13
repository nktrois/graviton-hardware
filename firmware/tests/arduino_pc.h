#pragma once
// Imitation minimale de l'Arduino pour faire tourner monture.ino sur PC : le port série passe par
// stdin/stdout, l'horloge peut être accélérée (variable d'environnement GRAVITON_ACCELERE).
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <mutex>
#include <string>
#include <thread>

using std::min;
using std::max;

#define HIGH 1
#define LOW 0
#define OUTPUT 1
#define INPUT 0

inline void pinMode(int, int) {}
// Niveaux des broches et fronts montants comptés avec le niveau de la broche DIR associée : les essais
// vérifient ainsi le vrai sens de rotation des moteurs, pas seulement la position annoncée.
inline int g_niveau[64];
inline long g_pas_signes[64];
inline int g_broche_dir[64];   // pour une broche STEP : sa broche DIR (renseignée par monture_pc.cpp)
inline void digitalWrite(int p, int v) {
  if (p < 0 || p >= 64) return;
  if (v && !g_niveau[p] && g_broche_dir[p]) g_pas_signes[p] += g_niveau[g_broche_dir[p]] ? 1 : -1;
  g_niveau[p] = v;
}
inline void delayMicroseconds(unsigned int) {}
inline void delay(unsigned long) {}

template <class T, class A, class B>
inline T constrain(T x, A a, B b) { return x < a ? (T)a : (x > b ? (T)b : x); }

inline double acceleration() {
  static double f = [] { const char *e = std::getenv("GRAVITON_ACCELERE"); return e ? std::atof(e) : 1.0; }();
  return f;
}

inline double secondesSim() {
  static auto t0 = std::chrono::steady_clock::now();
  double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
  return 0.001 + s * acceleration();
}

inline unsigned long micros() { return (unsigned long)(secondesSim() * 1e6); }
inline unsigned long millis() { return (unsigned long)(secondesSim() * 1e3); }

class String {
 public:
  std::string s;
  String() {}
  String(const char *c) : s(c) {}
  String(const std::string &x) : s(x) {}
  unsigned int length() const { return (unsigned int)s.size(); }
  const char *c_str() const { return s.c_str(); }
  bool startsWith(const char *p) const { return s.rfind(p, 0) == 0; }
  String substring(unsigned int a) const { return a >= s.size() ? String() : String(s.substr(a)); }
  String substring(unsigned int a, unsigned int b) const { return String(s.substr(a, b - a)); }
  long toInt() const { return std::atol(s.c_str()); }
  char operator[](int i) const { return s[i]; }
  bool operator==(const char *o) const { return s == o; }
  String &operator+=(char c) { s += c; return *this; }
  String &operator=(const char *c) { s = c; return *this; }
};

class SerieStdio {
  std::deque<char> file;
  std::mutex verrou;
  bool lancee = false;

 public:
  void begin(long) {
    if (lancee) return;
    lancee = true;
    std::thread([this] {
      int c;
      while ((c = std::getchar()) != EOF) {
        std::lock_guard<std::mutex> g(verrou);
        file.push_back((char)c);
      }
      // Fin de l'entrée : on laisse la boucle traiter ce qui reste avant de quitter.
      while (available()) std::this_thread::sleep_for(std::chrono::milliseconds(5));
      std::this_thread::sleep_for(std::chrono::milliseconds(100));
      std::fflush(stdout);
      std::_Exit(0);
    }).detach();
  }
  int available() { std::lock_guard<std::mutex> g(verrou); return (int)file.size(); }
  int read() {
    std::lock_guard<std::mutex> g(verrou);
    if (file.empty()) return -1;
    char c = file.front(); file.pop_front();
    return (unsigned char)c;
  }
  void print(const char *t) { std::fputs(t, stdout); std::fflush(stdout); }
  void print(char c) { std::fputc(c, stdout); std::fflush(stdout); }
};

inline SerieStdio Serial;
