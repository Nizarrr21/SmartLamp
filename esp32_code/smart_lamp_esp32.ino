/*
 * Smart Lamp Controller - ESP32
 * 
 * Hardware:
 * - ESP32 Dev Board
 * - LDR Sensor (GPIO 34)
 * - Motor Driver L298N (GPIO 26, 27, 14)
 * - Relay Module (GPIO 25)
 * - LED Strip 12V
 * 
 * MQTT Topics:
 * - esp32/ldr/status    (publish status)
 * - esp32/ldr/sensor    (publish sensor data)
 * - esp32/ldr/control   (subscribe for control)
 * - esp32/ldr/calibrate (subscribe for calibration)
 * 
 * Author: Smart Lamp Project
 * Date: October 2025
 */

#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>
#include <Preferences.h>

// ==================== KONFIGURASI - UBAH SESUAI KEBUTUHAN ====================

// WiFi Configuration
const char* ssid = "Rumah";              // ← UBAH SESUAI NAMA WIFI ANDA
const char* password = "waduhopoyo";     // ← UBAH SESUAI PASSWORD WIFI ANDA

// MQTT Configuration
const char* mqtt_server = "broker.hivemq.com";  // Broker MQTT (bisa pakai broker lokal)
const int mqtt_port = 1883;                      // Port MQTT default
const char* mqtt_user = "";                      // Kosongkan jika tanpa auth
const char* mqtt_password = "";                  // Kosongkan jika tanpa auth
const char* mqtt_client_id = "ESP32_LDR_Lamp";   // Client ID (harus unik)

// MQTT Topics - JANGAN DIUBAH (harus sama dengan Flutter App)
const char* topic_status = "esp32/ldr/status";
const char* topic_control = "esp32/ldr/control";
const char* topic_calibrate = "esp32/ldr/calibrate";
const char* topic_sensor = "esp32/ldr/sensor";

// ==================== PIN CONFIGURATION ====================

const int LDR_PIN = 34;         // Pin ADC untuk LDR sensor
const int RELAY_PIN = 25;       // Pin untuk relay module
const int ENA_PIN = 26;         // Pin PWM untuk motor driver (Enable A)
const int IN1_PIN = 27;         // Pin untuk motor driver (Input 1)
const int IN2_PIN = 14;         // Pin untuk motor driver (Input 2)
const int LED_BUILTIN_PIN = 2;  // LED built-in ESP32 (indicator)

// PWM Configuration untuk LED 12V
const int PWM_FREQ = 5000;      // Frequency 5 kHz
const int PWM_RESOLUTION = 8;   // Resolution 8-bit (0-255)

// ==================== VARIABLES ====================

WiFiClient espClient;
PubSubClient client(espClient);
Preferences preferences;

// System State
bool autoMode = true;           // Mode: true=auto, false=manual
bool relayState = false;        // Relay state: true=ON, false=OFF
int manualBrightness = 0;       // Manual brightness (0-255)
int currentBrightness = 0;      // Current LED brightness
int ldrValue = 0;               // Current LDR reading

// Calibration Values (stored in NVS)
int ldrMin = 0;                 // LDR minimum (gelap)
int ldrMax = 4095;              // LDR maximum (terang)
int thresholdRelay = 2000;      // Threshold untuk relay auto

// Timing
unsigned long lastSensorPublish = 0;
const long sensorPublishInterval = 2000;  // Publish every 2 seconds
unsigned long lastReconnect = 0;
const long reconnectInterval = 5000;      // Reconnect interval

// ==================== SETUP ====================

void setup() {
  Serial.begin(115200);
  delay(1000);
  
  Serial.println("\n\n=================================");
  Serial.println("    SMART LAMP CONTROLLER v1.0");
  Serial.println("=================================\n");
  
  // Initialize Preferences (NVS storage)
  preferences.begin("ldr-config", false);
  loadCalibration();
  
  // Setup GPIO Pins
  pinMode(RELAY_PIN, OUTPUT);
  pinMode(IN1_PIN, OUTPUT);
  pinMode(IN2_PIN, OUTPUT);
  pinMode(LED_BUILTIN_PIN, OUTPUT);
  
  // Initialize outputs
  digitalWrite(RELAY_PIN, LOW);
  digitalWrite(IN1_PIN, HIGH);   // Motor driver direction forward
  digitalWrite(IN2_PIN, LOW);
  
  // Setup PWM for LED 12V control (ESP32 Arduino Core 3.x)
  ledcAttach(ENA_PIN, PWM_FREQ, PWM_RESOLUTION);
  ledcWrite(ENA_PIN, 0);  // Start with LED OFF
  
  // Connect WiFi
  setupWiFi();
  
  // Setup MQTT
  client.setServer(mqtt_server, mqtt_port);
  client.setCallback(mqttCallback);
  
  Serial.println("✅ System Ready!\n");
  digitalWrite(LED_BUILTIN_PIN, HIGH);
}

// ==================== MAIN LOOP ====================

void loop() {
  // Check WiFi connection
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("⚠️ WiFi disconnected! Reconnecting...");
    setupWiFi();
  }
  
  // Reconnect MQTT if disconnected
  if (!client.connected()) {
    if (millis() - lastReconnect > reconnectInterval) {
      lastReconnect = millis();
      reconnectMQTT();
    }
  }
  client.loop();
  
  // Read LDR sensor
  ldrValue = analogRead(LDR_PIN);
  
  // Process control logic
  if (autoMode) {
    processAutoMode();
  } else {
    // Manual mode
    currentBrightness = manualBrightness;
    setLEDBrightness(currentBrightness);
  }
  
  // Publish sensor data periodically
  if (millis() - lastSensorPublish > sensorPublishInterval) {
    lastSensorPublish = millis();
    publishSensorData();
  }
  
  delay(50);  // Small delay for stability
}

// ==================== WIFI FUNCTIONS ====================

void setupWiFi() {
  delay(10);
  Serial.println("📡 Connecting to WiFi...");
  Serial.print("   SSID: ");
  Serial.println(ssid);
  
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    digitalWrite(LED_BUILTIN_PIN, !digitalRead(LED_BUILTIN_PIN));
    attempts++;
  }
  Serial.println();
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("✅ WiFi Connected!");
    Serial.print("   IP Address: ");
    Serial.println(WiFi.localIP());
    Serial.print("   RSSI: ");
    Serial.print(WiFi.RSSI());
    Serial.println(" dBm\n");
    digitalWrite(LED_BUILTIN_PIN, HIGH);
  } else {
    Serial.println("❌ WiFi Connection Failed!");
    Serial.println("   Please check SSID and password\n");
  }
}

// ==================== MQTT FUNCTIONS ====================

void reconnectMQTT() {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("⚠️ WiFi not connected, skipping MQTT...");
    return;
  }
  
  Serial.print("📡 Connecting to MQTT broker: ");
  Serial.print(mqtt_server);
  Serial.print(":");
  Serial.print(mqtt_port);
  Serial.print("...");
  
  if (client.connect(mqtt_client_id, mqtt_user, mqtt_password)) {
    Serial.println(" ✅ Connected!");
    
    // Subscribe to control topics
    client.subscribe(topic_control);
    client.subscribe(topic_calibrate);
    Serial.println("📬 Subscribed to topics:");
    Serial.println("   - " + String(topic_control));
    Serial.println("   - " + String(topic_calibrate));
    
    // Publish initial status
    publishStatus();
    Serial.println();
    
  } else {
    Serial.print(" ❌ Failed! rc=");
    Serial.println(client.state());
    
    // Debug error code
    switch(client.state()) {
      case -4: Serial.println("   → MQTT_CONNECTION_TIMEOUT"); break;
      case -3: Serial.println("   → MQTT_CONNECTION_LOST"); break;
      case -2: Serial.println("   → MQTT_CONNECT_FAILED"); break;
      case -1: Serial.println("   → MQTT_DISCONNECTED"); break;
      case 1: Serial.println("   → MQTT_CONNECT_BAD_PROTOCOL"); break;
      case 2: Serial.println("   → MQTT_CONNECT_BAD_CLIENT_ID"); break;
      case 3: Serial.println("   → MQTT_CONNECT_UNAVAILABLE"); break;
      case 4: Serial.println("   → MQTT_CONNECT_BAD_CREDENTIALS"); break;
      case 5: Serial.println("   → MQTT_CONNECT_UNAUTHORIZED"); break;
    }
    Serial.println("   Will retry in 5 seconds...\n");
  }
}

void mqttCallback(char* topic, byte* payload, unsigned int length) {
  String message = "";
  for (unsigned int i = 0; i < length; i++) {
    message += (char)payload[i];
  }
  
  Serial.println("📨 Message received:");
  Serial.println("   Topic: " + String(topic));
  Serial.println("   Payload: " + message);
  
  // Parse JSON
  StaticJsonDocument<256> doc;
  DeserializationError error = deserializeJson(doc, message);
  
  if (error) {
    Serial.println("❌ JSON parse failed: " + String(error.c_str()));
    return;
  }
  
  // Handle Control Commands
  if (strcmp(topic, topic_control) == 0) {
    handleControlCommand(doc);
  }
  
  // Handle Calibration Commands
  if (strcmp(topic, topic_calibrate) == 0) {
    handleCalibrationCommand(doc);
  }
  
  Serial.println();
}

void handleControlCommand(JsonDocument& doc) {
  bool statusChanged = false;
  
  // Set mode
  if (doc.containsKey("mode")) {
    String mode = doc["mode"].as<String>();
    autoMode = (mode == "auto");
    Serial.println("🔧 Mode: " + String(autoMode ? "AUTO" : "MANUAL"));
    statusChanged = true;
  }
  
  // Set brightness (manual mode)
  if (doc.containsKey("brightness")) {
    manualBrightness = doc["brightness"].as<int>();
    manualBrightness = constrain(manualBrightness, 0, 255);
    Serial.println("💡 Brightness: " + String(manualBrightness));
    statusChanged = true;
  }
  
  // Set relay (manual mode only)
  if (doc.containsKey("relay")) {
    if (!autoMode) {
      relayState = doc["relay"].as<bool>();
      digitalWrite(RELAY_PIN, relayState ? HIGH : LOW);
      Serial.println("⚡ Relay: " + String(relayState ? "ON" : "OFF"));
      statusChanged = true;
    } else {
      Serial.println("⚠️ Relay control ignored (Auto mode)");
    }
  }
  
  // Set threshold
  if (doc.containsKey("threshold")) {
    thresholdRelay = doc["threshold"].as<int>();
    thresholdRelay = constrain(thresholdRelay, 0, 4095);
    preferences.putInt("threshold", thresholdRelay);
    Serial.println("📏 Threshold: " + String(thresholdRelay));
    statusChanged = true;
  }
  
  if (statusChanged) {
    publishStatus();
  }
}

void handleCalibrationCommand(JsonDocument& doc) {
  if (!doc.containsKey("action")) return;
  
  String action = doc["action"].as<String>();
  Serial.println("🎯 Calibration: " + action);
  
  if (action == "set_min") {
    ldrMin = ldrValue;
    preferences.putInt("ldrMin", ldrMin);
    Serial.println("   LDR Min set to: " + String(ldrMin));
    
  } else if (action == "set_max") {
    ldrMax = ldrValue;
    preferences.putInt("ldrMax", ldrMax);
    Serial.println("   LDR Max set to: " + String(ldrMax));
    
  } else if (action == "reset") {
    ldrMin = 0;
    ldrMax = 4095;
    preferences.putInt("ldrMin", ldrMin);
    preferences.putInt("ldrMax", ldrMax);
    Serial.println("   Reset to default (0-4095)");
  }
  
  publishStatus();
}

// ==================== CONTROL LOGIC ====================

void processAutoMode() {
  // Map LDR value to brightness (0-255)
  int mappedValue = map(ldrValue, ldrMin, ldrMax, 0, 255);
  mappedValue = constrain(mappedValue, 0, 255);
  
  // Inversi: LDR rendah (gelap) = LED terang
  currentBrightness = 255 - mappedValue;
  
  // Set LED brightness
  setLEDBrightness(currentBrightness);
  
  // Control relay based on threshold
  bool newRelayState = (ldrValue < thresholdRelay);
  if (newRelayState != relayState) {
    relayState = newRelayState;
    digitalWrite(RELAY_PIN, relayState ? HIGH : LOW);
    Serial.println("⚡ Relay Auto: " + String(relayState ? "ON" : "OFF") + 
                   " (LDR=" + String(ldrValue) + ")");
    publishStatus();
  }
}

void setLEDBrightness(int brightness) {
  // Control motor driver for 12V LED
  // ENA controls speed/brightness with PWM
  // IN1=HIGH, IN2=LOW for forward direction (ON)
  brightness = constrain(brightness, 0, 255);
  ledcWrite(ENA_PIN, brightness);
}

// ==================== MQTT PUBLISH ====================

void publishSensorData() {
  if (!client.connected()) return;
  
  StaticJsonDocument<256> doc;
  doc["ldr_raw"] = ldrValue;
  doc["ldr_percentage"] = map(ldrValue, ldrMin, ldrMax, 0, 100);
  doc["brightness"] = currentBrightness;
  doc["relay"] = relayState;
  doc["mode"] = autoMode ? "auto" : "manual";
  
  char jsonBuffer[256];
  serializeJson(doc, jsonBuffer);
  
  client.publish(topic_sensor, jsonBuffer);
  
  // Debug output (setiap 10 detik)
  static unsigned long lastDebug = 0;
  if (millis() - lastDebug > 10000) {
    lastDebug = millis();
    Serial.println("📊 Sensor: LDR=" + String(ldrValue) + 
                   ", Brightness=" + String(currentBrightness) +
                   ", Relay=" + String(relayState ? "ON" : "OFF"));
  }
}

void publishStatus() {
  if (!client.connected()) return;
  
  StaticJsonDocument<512> doc;
  doc["mode"] = autoMode ? "auto" : "manual";
  doc["relay"] = relayState;
  doc["brightness"] = currentBrightness;
  doc["manual_brightness"] = manualBrightness;
  doc["ldr_value"] = ldrValue;
  doc["ldr_min"] = ldrMin;
  doc["ldr_max"] = ldrMax;
  doc["threshold"] = thresholdRelay;
  doc["wifi_rssi"] = WiFi.RSSI();
  doc["ip"] = WiFi.localIP().toString();
  
  char jsonBuffer[512];
  serializeJson(doc, jsonBuffer);
  
  client.publish(topic_status, jsonBuffer);
  Serial.println("✉️ Status published");
}

// ==================== PREFERENCES ====================

void loadCalibration() {
  ldrMin = preferences.getInt("ldrMin", 0);
  ldrMax = preferences.getInt("ldrMax", 4095);
  thresholdRelay = preferences.getInt("threshold", 2000);
  
  Serial.println("📖 Calibration loaded from NVS:");
  Serial.println("   LDR Min: " + String(ldrMin));
  Serial.println("   LDR Max: " + String(ldrMax));
  Serial.println("   Threshold: " + String(thresholdRelay) + "\n");
}
