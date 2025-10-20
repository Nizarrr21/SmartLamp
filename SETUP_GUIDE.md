# Smart Lamp - Setup Guide

## 📋 Daftar Isi
1. [Hardware Setup](#hardware-setup)
2. [ESP32 Setup](#esp32-setup)
3. [Flutter App Setup](#flutter-app-setup)
4. [Testing Koneksi](#testing-koneksi)
5. [Troubleshooting](#troubleshooting)

---

## 🔧 Hardware Setup

### Komponen yang Dibutuhkan
- ESP32 Development Board
- Sensor LDR (Light Dependent Resistor)
- Motor Driver L298N (atau sejenis)
- LED Strip 12V
- Relay Module
- Resistor 10kΩ (untuk LDR)
- Power Supply 12V
- Kabel jumper

### Skema Koneksi

```
ESP32 Pin Connections:
┌─────────────────────────────────────┐
│ ESP32          →  Komponen          │
├─────────────────────────────────────┤
│ GPIO 34 (ADC)  →  LDR (dengan 10kΩ) │
│ GPIO 25        →  Relay Module      │
│ GPIO 26 (ENA)  →  Motor Driver ENA  │
│ GPIO 27 (IN1)  →  Motor Driver IN1  │
│ GPIO 14 (IN2)  →  Motor Driver IN2  │
│ GPIO 2         →  LED Built-in      │
│ GND            →  Common Ground     │
│ 3.3V           →  LDR & Relay VCC   │
└─────────────────────────────────────┘

Motor Driver to LED:
┌──────────────────────────────┐
│ Motor Driver  →  LED Strip   │
├──────────────────────────────┤
│ OUT1          →  LED (+)     │
│ OUT2          →  LED (-)     │
│ 12V           →  Power (+)   │
│ GND           →  Power (-)   │
└──────────────────────────────┘
```

### Catatan Penting
- LDR terhubung antara 3.3V dan GPIO34, dengan resistor 10kΩ ke GND
- Motor Driver mengontrol LED 12V dengan PWM
- Relay untuk beban eksternal (lampu pijar, dll)

---

## 📡 ESP32 Setup

### 1. Install Arduino IDE
Download dari: https://www.arduino.cc/en/software

### 2. Install ESP32 Board
1. Buka **File → Preferences**
2. Tambahkan URL di **Additional Board Manager URLs**:
   ```
   https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
   ```
3. Buka **Tools → Board → Boards Manager**
4. Cari "ESP32" dan install

### 3. Install Libraries
**Tools → Manage Libraries**, install:
- `PubSubClient` by Nick O'Leary
- `ArduinoJson` by Benoit Blanchon

### 4. Upload Code

```cpp
// Ubah konfigurasi WiFi sesuai jaringan Anda
const char* ssid = "NAMA_WIFI_ANDA";
const char* password = "PASSWORD_WIFI_ANDA";

// MQTT Settings (default menggunakan broker publik)
const char* mqtt_server = "broker.hivemq.com";
const int mqtt_port = 1883;
const char* mqtt_client_id = "ESP32_LDR_Lamp";

// MQTT Topics (JANGAN DIUBAH - harus sama dengan Flutter App)
const char* topic_status = "esp32/ldr/status";
const char* topic_control = "esp32/ldr/control";
const char* topic_calibrate = "esp32/ldr/calibrate";
const char* topic_sensor = "esp32/ldr/sensor";
```

### 5. Upload & Monitor
1. Pilih Board: **ESP32 Dev Module**
2. Pilih Port COM yang sesuai
3. Upload code
4. Buka **Serial Monitor** (115200 baud)
5. Perhatikan output:
   ```
   WiFi connected
   IP address: 192.168.x.x
   Attempting MQTT connection...connected
   Status published
   System Ready!
   ```

---

## 📱 Flutter App Setup

### 1. Install Flutter
Download dari: https://flutter.dev/docs/get-started/install

### 2. Clone & Setup Project
```bash
cd "c:\Users\Nizarrr\Documents\Smart Lamp\smartlamp"
flutter pub get
```

### 3. Run App

**Untuk Android:**
```bash
flutter run
```

**Untuk Windows:**
```bash
flutter run -d windows
```

**Untuk Web:**
```bash
flutter run -d chrome
```

### 4. Konfigurasi MQTT di App

1. Buka aplikasi
2. Tap menu **⚙️ Pengaturan**
3. Masukkan konfigurasi MQTT:
   ```
   Broker: broker.hivemq.com
   Port: 1883
   Client ID: FlutterApp_SmartLamp
   ```
4. Tap **Hubungkan**
5. Status berubah menjadi "Terhubung" ✅

---

## 🧪 Testing Koneksi

### Test 1: ESP32 ke MQTT Broker

**Serial Monitor harus menampilkan:**
```
WiFi connected
IP address: 192.168.1.100
Attempting MQTT connection...connected
Subscribed to topics
Status published
```

**Jika gagal:**
- Cek WiFi credentials
- Cek koneksi internet
- Coba broker lain: `mqtt.eclipseprojects.io`

### Test 2: Menggunakan MQTT Explorer

1. Download **MQTT Explorer**: http://mqtt-explorer.com/
2. Connect ke `broker.hivemq.com:1883`
3. Subscribe ke `esp32/ldr/#`
4. Seharusnya muncul data setiap 2 detik di:
   - `esp32/ldr/status`
   - `esp32/ldr/sensor`

### Test 3: Kontrol Manual dari MQTT Explorer

**Test Brightness:**
```json
Topic: esp32/ldr/control
Payload: {"mode":"manual","brightness":255}
```
LED harus menyala penuh.

**Test Mode Auto:**
```json
Topic: esp32/ldr/control
Payload: {"mode":"auto"}
```
LED menyesuaikan dengan cahaya.

**Test Relay:**
```json
Topic: esp32/ldr/control
Payload: {"mode":"manual","relay":true}
```
Relay harus ON.

### Test 4: Flutter App

1. Pastikan ESP32 connected & publishing
2. Connect Flutter app ke broker yang sama
3. Buka **Control Screen**
4. Cek data sensor update real-time
5. Ubah mode ke Manual
6. Geser slider brightness
7. LED harus respond

---

## 🔍 Troubleshooting

### Problem 1: ESP32 tidak connect WiFi

**Gejala:** Serial Monitor stuck di "Connecting to WiFi..."

**Solusi:**
```cpp
// Pastikan SSID dan password benar (case sensitive)
const char* ssid = "NAMA_WIFI_ANDA";
const char* password = "PASSWORD_WIFI_ANDA";

// Coba reset WiFi settings
WiFi.disconnect(true);
delay(1000);
WiFi.begin(ssid, password);
```

### Problem 2: ESP32 tidak connect MQTT

**Gejala:** `failed, rc=-2` atau `MQTT_CONNECT_FAILED`

**Solusi:**
1. Cek koneksi internet ESP32
2. Ping broker dari komputer:
   ```bash
   ping broker.hivemq.com
   ```
3. Coba broker alternatif:
   ```cpp
   const char* mqtt_server = "mqtt.eclipseprojects.io";
   ```
4. Pastikan Client ID unik (jangan sama dengan Flutter app)

### Problem 3: Client ID Conflict

**Gejala:** ESP32 terus disconnect/reconnect

**Solusi:**
```cpp
// Buat Client ID unik dengan MAC address
String clientId = "ESP32_" + String((uint32_t)ESP.getEfuseMac(), HEX);
```

### Problem 4: Flutter App tidak terima data

**Gejala:** Status "Terhubung" tapi data sensor tidak update

**Checklist:**
- [ ] ESP32 publishing? (cek Serial Monitor)
- [ ] Topic sama? (esp32/ldr/sensor)
- [ ] Broker sama dengan ESP32?
- [ ] Client ID berbeda dari ESP32?

**Test Subscribe Manual:**
```bash
mosquitto_sub -h broker.hivemq.com -t "esp32/ldr/#" -v
```

### Problem 5: LED tidak merespon

**Gejala:** Command terkirim tapi LED tidak berubah

**Checklist:**
- [ ] Mode Manual? (cek Serial Monitor "Mode: MANUAL")
- [ ] Koneksi hardware benar?
- [ ] PWM pin correct? (GPIO 26 untuk ENA)
- [ ] Motor driver dapat power 12V?

**Test Direct Control:**
```cpp
// Tambahkan di loop() untuk test
ledcWrite(ENA_PIN, 255); // Full brightness
delay(2000);
ledcWrite(ENA_PIN, 0);   // Off
delay(2000);
```

### Problem 6: Sensor LDR tidak akurat

**Gejala:** Nilai LDR selalu 0 atau 4095

**Solusi:**
1. Cek koneksi LDR:
   - LDR → 3.3V dan GPIO34
   - Resistor 10kΩ → GPIO34 dan GND
2. Test baca ADC:
   ```cpp
   void loop() {
     int val = analogRead(34);
     Serial.println(val);
     delay(1000);
   }
   ```
3. Kalibrasi ulang di app:
   - Tutup LDR → Set Min
   - Buka LDR → Set Max

---

## 📊 MQTT Message Format

### Status Message (ESP32 → App)
```json
{
  "mode": "auto",
  "relay": true,
  "brightness": 180,
  "manual_brightness": 0,
  "ldr_value": 1250,
  "ldr_min": 0,
  "ldr_max": 4095,
  "threshold": 2000,
  "wifi_rssi": -45,
  "ip": "192.168.1.100"
}
```

### Sensor Data (ESP32 → App)
```json
{
  "ldr_raw": 1250,
  "ldr_percentage": 30,
  "brightness": 180,
  "relay": true,
  "mode": "auto"
}
```

### Control Command (App → ESP32)
```json
// Set mode
{"mode": "auto"}
{"mode": "manual"}

// Set brightness (manual mode)
{"brightness": 255}

// Set relay (manual mode)
{"relay": true}

// Set threshold
{"threshold": 2000}
```

### Calibration Command (App → ESP32)
```json
{"action": "set_min"}
{"action": "set_max"}
{"action": "reset"}
```

---

## 🎯 Features

### ✅ Mode Otomatis
- LED brightness menyesuaikan dengan cahaya sekitar (inversi)
- Gelap = LED terang, Terang = LED redup
- Relay ON jika LDR < threshold

### ✅ Mode Manual
- Kontrol brightness LED (0-255)
- Kontrol relay ON/OFF
- Override sensor LDR

### ✅ Kalibrasi
- Set nilai minimum LDR (gelap)
- Set nilai maximum LDR (terang)
- Atur threshold relay

### ✅ Penjadwalan
- Schedule ON/OFF otomatis
- Schedule berdasarkan waktu
- Pilih hari dalam seminggu

### ✅ Monitoring
- Real-time sensor data
- Visualisasi grafik
- Status koneksi WiFi & MQTT

---

## 📞 Support

Jika masih ada masalah:
1. Cek file `MQTT_TROUBLESHOOTING.md`
2. Enable debug logging di kedua sisi
3. Monitor dengan MQTT Explorer
4. Cek Serial Monitor ESP32

**Happy Smart Lighting! 💡**
