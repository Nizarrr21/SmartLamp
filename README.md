# Smart Lamp - IoT Lighting Control System

Aplikasi Flutter untuk mengontrol lampu pintar berbasis ESP32 dengan sensor LDR (Light Dependent Resistor).

## Fitur

### 1. **Kontrol Otomatis & Manual**
   - Mode AUTO: Lampu menyesuaikan kecerahan berdasarkan cahaya sekitar
   - Mode MANUAL: Kontrol manual dengan PWM 3 channel independen

### 2. **Kalibrasi Sensor**
   - Kalibrasi nilai minimum (kondisi gelap)
   - Kalibrasi nilai maksimum (kondisi terang)
   - Pengaturan threshold untuk mode otomatis
   - Reset ke nilai default

### 3. **Penjadwalan Otomatis**
   - Tambah, edit, dan hapus jadwal
   - Pilih hari-hari tertentu (Sen-Min)
   - Atur aksi: Nyala, Mati, Auto, atau PWM Manual
   - Enable/disable jadwal

### 4. **Kontrol 3 Channel LED PWM**
   - Kontrol semua channel sekaligus
   - Kontrol individual per channel
   - Range: 0-255
   - Visual slider dengan warna berbeda per channel

### 5. **Visualisasi Real-time**
   - Tampilan sensor LDR dengan gauge
   - Visualisasi lampu dengan efek glow
   - Indikator status relay
   - Grafik brightness

### 6. **Koneksi MQTT**
   - Konfigurasi broker MQTT
   - Status koneksi real-time
   - Auto-reconnect

## Hardware Requirements

- ESP32 Development Board
- LDR Sensor
- 3x LED atau LED Strip dengan driver
- 1x Relay Module
- Resistor dan komponen pendukung

## Pin Configuration (ESP32)

```
LDR_PIN = 34           // Analog input untuk sensor LDR
LED_PWM_PIN1 = 25      // PWM Channel 1
LED_PWM_PIN2 = 26      // PWM Channel 2
LED_PWM_PIN3 = 27      // PWM Channel 3
RELAY_PIN = 32         // Digital output untuk relay
LED_STATUS = 2         // Built-in LED
```

## MQTT Topics

```
esp32/ldr/status        // Status device (mode, PWM, threshold, dll)
esp32/ldr/command       // Command dari aplikasi ke ESP32
esp32/ldr/sensor        // Data sensor real-time
esp32/ldr/calibration   // Command kalibrasi
```

## Installation

### 1. Setup ESP32

1. Install Arduino IDE dan ESP32 Board Manager
2. Install library yang diperlukan:
   - WiFi
   - PubSubClient
   - ArduinoJson
   - EEPROM

3. Update konfigurasi WiFi di kode ESP32:
   ```cpp
   const char* ssid = "YOUR_WIFI_SSID";
   const char* password = "YOUR_WIFI_PASSWORD";
   ```

4. Upload kode ke ESP32

### 2. Setup Flutter App

1. Install Flutter SDK: https://flutter.dev/docs/get-started/install

2. Clone repository dan install dependencies:
   ```bash
   cd smartlamp
   flutter pub get
   ```

3. Jalankan aplikasi:
   ```bash
   flutter run
   ```

## Configuration

### MQTT Broker

Di aplikasi, buka **Settings** dan masukkan:
- **Broker**: broker.hivemq.com (atau broker Anda)
- **Port**: 1883
- **Client ID**: ESP32_LDR_Lamp

## Usage

### Mode Otomatis

1. Pilih mode **Auto** di tab Kontrol
2. Lampu akan menyesuaikan brightness berdasarkan:
   - LDR < Threshold Low: Lampu menyala penuh (255)
   - LDR > Threshold High: Lampu mati (0)
   - Di antara: Brightness proporsional

### Mode Manual

1. Pilih mode **Manual** di tab Kontrol
2. Geser slider untuk mengatur brightness:
   - **Semua Channel**: Kontrol bersamaan
   - **Individual**: Kontrol per channel
3. Toggle relay ON/OFF

### Penjadwalan

1. Buka tab **Jadwal**
2. Tekan tombol **+** untuk tambah jadwal
3. Isi: Nama jadwal, Waktu, Hari, Aksi
4. Jadwal akan dijalankan otomatis

## Author

Smart Lamp IoT System - ESP32 + Flutter + MQTT
