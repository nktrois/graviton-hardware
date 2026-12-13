#pragma once
#include <Arduino.h>

// Configuration sans bibliothèque externe des registres TMC2209 par UART half-duplex 1-fil (9600 bauds bit-bang précis).
// Avantage sur ESP32-C6 : fonctionne sur N'IMPORTE QUELLE paire de GPIO (y compris LP_GPIO 6/7) sans dépendre du mux UART1.

static uint8_t tmcCrc8(const uint8_t *buf, uint8_t len) {
  uint8_t crc = 0;
  for (uint8_t i = 0; i < len; i++) {
    uint8_t b = buf[i];
    for (uint8_t j = 0; j < 8; j++) {
      if ((crc >> 7) ^ (b & 0x01)) crc = (crc << 1) ^ 0x07;
      else crc = (crc << 1);
      b >>= 1;
    }
  }
  return crc;
}

static inline void tmcTxOctet(int pinTx, uint8_t b) {
  // 9600 bauds = 104 µs / bit (8N1, LSB first)
  digitalWrite(pinTx, LOW);          // Start bit
  delayMicroseconds(104);
  for (uint8_t i = 0; i < 8; i++) {
    digitalWrite(pinTx, (b & 0x01) ? HIGH : LOW);
    delayMicroseconds(104);
    b >>= 1;
  }
  digitalWrite(pinTx, HIGH);         // Stop bit
  delayMicroseconds(104);
}

static void tmcEcrireBB(int pinRx, int pinTx, uint8_t addr, uint8_t reg, uint32_t val) {
  pinMode(pinRx, INPUT);
  pinMode(pinTx, OUTPUT);
  digitalWrite(pinTx, HIGH);
  delayMicroseconds(300);

  uint8_t trame[8];
  trame[0] = 0x05;
  trame[1] = addr & 0x03;
  trame[2] = reg | 0x80;
  trame[3] = (val >> 24) & 0xFF;
  trame[4] = (val >> 16) & 0xFF;
  trame[5] = (val >> 8)  & 0xFF;
  trame[6] = val & 0xFF;
  trame[7] = tmcCrc8(trame, 7);

  noInterrupts();
  for (int i = 0; i < 8; i++) tmcTxOctet(pinTx, trame[i]);
  interrupts();
  delay(3);
}

static bool tmcLireBB(int pinRx, int pinTx, uint8_t addr, uint8_t reg, uint32_t &valOut, int *nbOctetsOut = nullptr) {
  pinMode(pinRx, INPUT);
  pinMode(pinTx, OUTPUT);
  digitalWrite(pinTx, HIGH);
  delayMicroseconds(400);

  uint8_t req[4];
  req[0] = 0x05;
  req[1] = addr & 0x03;
  req[2] = reg & 0x7F;
  req[3] = tmcCrc8(req, 3);

  uint8_t rep[8] = {0};
  int lus = 0;

  noInterrupts();
  for (int i = 0; i < 4; i++) tmcTxOctet(pinTx, req[i]);
  // Après le dernier stop bit de req[3], le TMC2209 attend SENDDELAY (~8 bits = ~830 µs) puis répond 8 octets !
  for (int oct = 0; oct < 8; oct++) {
    // Attend le front descendant du start bit (timeout 4000 µs)
    unsigned long t0 = micros();
    while (digitalRead(pinRx) == HIGH) {
      if ((micros() - t0) > 4000UL) { interrupts(); if (nbOctetsOut) *nbOctetsOut = lus; return false; }
    }
    // On se place au milieu du bit 0 (1,5 bit = 156 µs après le front descendant du start bit)
    delayMicroseconds(156);
    uint8_t v = 0;
    for (uint8_t bit = 0; bit < 8; bit++) {
      if (digitalRead(pinRx) == HIGH) v |= (1 << bit);
      delayMicroseconds(104);
    }
    rep[oct] = v;
    lus++;
    // Attend la moitié du stop bit (remonte à HIGH) avant de guetter le prochain start bit
    unsigned long ts = micros();
    while (digitalRead(pinRx) == LOW && (micros() - ts) < 120UL) {}
  }
  interrupts();

  if (nbOctetsOut) *nbOctetsOut = lus;
  if (rep[0] == 0x05 && rep[1] == 0xFF && rep[2] == (reg & 0x7F) && tmcCrc8(rep, 7) == rep[7]) {
    valOut = ((uint32_t)rep[3] << 24) | ((uint32_t)rep[4] << 16) |
             ((uint32_t)rep[5] << 8)  |  (uint32_t)rep[6];
    return true;
  }
  return false;
}

static uint8_t tmcCourantCS(int maRms, float rSense) {
  float num = (maRms / 1000.0f) * 1.4142f * 32.0f * (rSense + 0.02f);
  int cs = (int)lroundf(num / 0.325f) - 1;
  return (uint8_t)constrain(cs, 0, 31);
}

static uint8_t tmcCodeMres(long micropas) {
  switch (micropas) {
    case 256: return 0;
    case 128: return 1;
    case 64:  return 2;
    case 32:  return 3;
    case 16:  return 4;
    case 8:   return 5;
    case 4:   return 6;
    case 2:   return 7;
    default:  return 8;
  }
}

static void tmcConfigurerBB(int pinRx, int pinTx, uint8_t addr, long micropas, int maRun, int maHold, float rSense) {
  // GCONF (0x00) : I_scale_analog=0 (ignore le potar VREF !), pdn_disable=1 (bit 6), mstep_reg_select=1 (bit 7), StealthChop
  tmcEcrireBB(pinRx, pinTx, addr, 0x00, 0x000000C0UL);
  // IHOLD_IRUN (0x10) : IHOLD | (IRUN << 8) | (IHOLDDELAY << 16)
  uint8_t irun  = tmcCourantCS(maRun, rSense);
  uint8_t ihold = tmcCourantCS(maHold, rSense);
  uint32_t iholdIrun = (uint32_t)ihold | ((uint32_t)irun << 8) | (4UL << 16);
  tmcEcrireBB(pinRx, pinTx, addr, 0x10, iholdIrun);
  // TPOWERDOWN (0x11) ~ 0,4 s (réduit vite le courant à l'arrêt)
  tmcEcrireBB(pinRx, pinTx, addr, 0x11, 10UL);
  // CHOPCONF (0x6C) : intpol=1 (bit 28 -> 1/256), MRES bits 24..27
  uint32_t mres = (uint32_t)tmcCodeMres(micropas) & 0x0F;
  uint32_t chopconf = 0x10000053UL | (mres << 24);
  tmcEcrireBB(pinRx, pinTx, addr, 0x6C, chopconf);
}
