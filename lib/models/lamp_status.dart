class LampStatus {
  String mode; // "auto" or "manual"
  int brightness;
  int manualBrightness;
  bool relay;
  int threshold;
  int ldrMin;
  int ldrMax;
  int ldrValue;
  int wifiRssi;
  String ip;

  LampStatus({
    this.mode = 'auto',
    this.brightness = 0,
    this.manualBrightness = 0,
    this.relay = false,
    this.threshold = 500,    // Default threshold ESP8266
    this.ldrMin = 0,         // ESP8266 ADC min
    this.ldrMax = 1023,      // ESP8266 ADC max (bukan 4095)
    this.ldrValue = 0,
    this.wifiRssi = 0,
    this.ip = '',
  });

  factory LampStatus.fromJson(Map<String, dynamic> json) {
    return LampStatus(
      mode: json['mode'] ?? 'auto',
      brightness: json['brightness'] ?? 0,
      manualBrightness: json['manual_brightness'] ?? 0,
      relay: json['relay'] ?? false,
      threshold: json['threshold'] ?? 500,
      ldrMin: json['ldr_min'] ?? 0,
      ldrMax: json['ldr_max'] ?? 1023,
      ldrValue: json['ldr_value'] ?? 0,
      wifiRssi: json['wifi_rssi'] ?? 0,
      ip: json['ip'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mode': mode,
      'brightness': brightness,
      'manual_brightness': manualBrightness,
      'relay': relay,
      'threshold': threshold,
      'ldr_min': ldrMin,
      'ldr_max': ldrMax,
      'ldr_value': ldrValue,
      'wifi_rssi': wifiRssi,
      'ip': ip,
    };
  }
}

class SensorData {
  int ldrRaw;
  int ldrPercentage;
  int brightness;
  bool relay;
  String mode;

  SensorData({
    this.ldrRaw = 0,
    this.ldrPercentage = 0,
    this.brightness = 0,
    this.relay = false,
    this.mode = 'auto',
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      ldrRaw: json['ldr_raw'] ?? 0,
      ldrPercentage: json['ldr_percentage'] ?? 0,
      brightness: json['brightness'] ?? 0,
      relay: json['relay'] ?? false,
      mode: json['mode'] ?? 'auto',
    );
  }
}
