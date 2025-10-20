# MQTT Troubleshooting Guide

## Masalah: Tidak Bisa Terkoneksi ke MQTT

### Checklist Debugging

#### 1. **Cek ESP32**
- [ ] ESP32 sudah terhubung ke WiFi? (Cek Serial Monitor)
- [ ] ESP32 mendapat IP address?
- [ ] ESP32 berhasil connect ke MQTT broker?
- [ ] ESP32 publish status?

**Serial Monitor Output yang Benar:**
```
WiFi connected
IP address: 192.168.x.x
Attempting MQTT connection...connected
Status published
```

#### 2. **Cek Broker MQTT**
Gunakan broker publik untuk testing:
- **HiveMQ**: `broker.hivemq.com:1883`
- **Eclipse**: `mqtt.eclipseprojects.io:1883`
- **Mosquitto Test**: `test.mosquitto.org:1883`

#### 3. **Cek Topics MQTT**
Pastikan topics sesuai:
```
esp32/ldr/status     → Status ESP32
esp32/ldr/control    → Kontrol dari App
esp32/ldr/sensor     → Data sensor
esp32/ldr/calibrate  → Kalibrasi
```

#### 4. **Testing dengan MQTT Client**

**Install MQTT Explorer:**
- Download: http://mqtt-explorer.com/
- Connect ke `broker.hivemq.com:1883`
- Subscribe ke `esp32/ldr/#`
- Lihat apakah ada data dari ESP32

**Atau gunakan MQTTX:**
- Download: https://mqttx.app/
- Lebih modern dan user-friendly

#### 5. **Testing Manual**

**Test Subscribe (dengarkan ESP32):**
```bash
mosquitto_sub -h broker.hivemq.com -t "esp32/ldr/#" -v
```

**Test Publish (kirim ke ESP32):**
```bash
# Nyalakan lampu manual
mosquitto_pub -h broker.hivemq.com -t "esp32/ldr/control" -m '{"mode":"manual","brightness":255}'

# Mode auto
mosquitto_pub -h broker.hivemq.com -t "esp32/ldr/control" -m '{"mode":"auto"}'

# Set threshold
mosquitto_pub -h broker.hivemq.com -t "esp32/ldr/control" -m '{"threshold":1500}'
```

### Solusi Umum

#### A. ESP32 Tidak Connect ke WiFi
```cpp
// Pastikan SSID dan Password benar
const char* ssid = "Rumah";
const char* password = "waduhopoyo";

// Coba ganti dengan WiFi lain untuk testing
```

#### B. ESP32 Connect WiFi tapi Tidak ke MQTT
```cpp
// Coba broker lain
const char* mqtt_server = "mqtt.eclipseprojects.io";

// Atau gunakan IP broker lokal
const char* mqtt_server = "192.168.1.100";
```

#### C. Client ID Conflict
```cpp
// Buat client ID unik
String clientId = "ESP32_LDR_" + String(ESP.getEfuseMac());
```

#### D. Flutter App Tidak Connect
1. Cek settings di aplikasi (Settings Screen)
2. Pastikan broker sama dengan ESP32
3. Client ID harus berbeda dari ESP32
4. Port default: 1883

### Kode ESP32 yang Diperbaiki

#### Tambahkan Debugging Detail:
```cpp
void reconnectMQTT() {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi not connected, reconnecting...");
    setupWiFi();
    return;
  }
  
  Serial.print("Attempting MQTT connection to ");
  Serial.print(mqtt_server);
  Serial.print(":");
  Serial.print(mqtt_port);
  Serial.print("...");
  
  // Generate unique client ID
  String clientId = String(mqtt_client_id) + "-" + String(random(0xffff), HEX);
  
  if (client.connect(clientId.c_str(), mqtt_user, mqtt_password)) {
    Serial.println("connected!");
    Serial.print("Client ID: ");
    Serial.println(clientId);
    
    // Subscribe
    client.subscribe(topic_control);
    client.subscribe(topic_calibrate);
    Serial.println("Subscribed to topics");
    
    // Publish status
    publishStatus();
    
  } else {
    Serial.print("failed, rc=");
    Serial.print(client.state());
    Serial.println();
    
    // Debug connection state
    switch(client.state()) {
      case -4: Serial.println("MQTT_CONNECTION_TIMEOUT"); break;
      case -3: Serial.println("MQTT_CONNECTION_LOST"); break;
      case -2: Serial.println("MQTT_CONNECT_FAILED"); break;
      case -1: Serial.println("MQTT_DISCONNECTED"); break;
      case 0: Serial.println("MQTT_CONNECTED"); break;
      case 1: Serial.println("MQTT_CONNECT_BAD_PROTOCOL"); break;
      case 2: Serial.println("MQTT_CONNECT_BAD_CLIENT_ID"); break;
      case 3: Serial.println("MQTT_CONNECT_UNAVAILABLE"); break;
      case 4: Serial.println("MQTT_CONNECT_BAD_CREDENTIALS"); break;
      case 5: Serial.println("MQTT_CONNECT_UNAUTHORIZED"); break;
    }
  }
}
```

#### Tambahkan WiFi Reconnect:
```cpp
void loop() {
  // Check WiFi
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi disconnected, reconnecting...");
    setupWiFi();
  }
  
  // Reconnect MQTT
  if (!client.connected()) {
    if (millis() - lastReconnect > reconnectInterval) {
      lastReconnect = millis();
      reconnectMQTT();
    }
  }
  client.loop();
  
  // ... rest of code
}
```

### Testing Step by Step

#### Step 1: Test ESP32 WiFi
```
1. Upload code ke ESP32
2. Buka Serial Monitor (115200 baud)
3. Reset ESP32
4. Lihat output WiFi connected dan IP address
```

#### Step 2: Test MQTT Connection
```
1. Pastikan WiFi connected
2. Lihat "Attempting MQTT connection...connected"
3. Lihat "Status published"
```

#### Step 3: Test dengan MQTT Explorer
```
1. Buka MQTT Explorer
2. Connect ke broker.hivemq.com:1883
3. Subscribe ke esp32/ldr/#
4. Lihat apakah data muncul setiap 2 detik
```

#### Step 4: Test Control dari MQTT Explorer
```
1. Publish ke esp32/ldr/control
2. Payload: {"mode":"manual","brightness":255}
3. Cek LED menyala
4. Lihat response di esp32/ldr/status
```

#### Step 5: Test Flutter App
```
1. Buka Settings di app
2. Masukkan broker: broker.hivemq.com
3. Port: 1883
4. Client ID: FlutterApp (beda dari ESP32)
5. Tap "Hubungkan"
6. Lihat status "Terhubung"
```

### Network Requirements

#### Firewall:
- Port 1883 (MQTT) harus terbuka
- Jika pakai broker lokal, pastikan tidak diblock

#### Router:
- ESP32 dan Phone harus di network yang sama (untuk broker lokal)
- Atau keduanya bisa akses internet (untuk broker publik)

### Monitoring Real-time

#### Serial Monitor Output Normal:
```
WiFi connected
IP address: 192.168.1.100
Attempting MQTT connection...connected!
Client ID: ESP32_LDR_Lamp-a3f2
Subscribed to topics
Status published
LDR: 1250, Brightness: 180, Relay: ON
```

#### MQTT Explorer:
- Harus ada update di `esp32/ldr/sensor` setiap 2 detik
- Saat control, langsung terlihat response di `esp32/ldr/status`

### Tips Debugging

1. **Gunakan Serial.println() banyak-banyak**
2. **Test dengan MQTT client dulu sebelum test app**
3. **Pastikan topic string sama persis (case sensitive)**
4. **Cek JSON format dengan validator online**
5. **Monitor dengan Wireshark untuk debugging mendalam**

### Contact & Resources

- **MQTT Documentation**: https://mqtt.org/
- **PubSubClient Library**: https://pubsubclient.knolleary.net/
- **MQTT Explorer**: http://mqtt-explorer.com/
- **HiveMQ Public Broker**: https://www.hivemq.com/public-mqtt-broker/
