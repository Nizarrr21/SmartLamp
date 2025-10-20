import 'package:flutter/foundation.dart';
import '../models/lamp_status.dart';
import '../services/mqtt_service.dart';

class LampProvider with ChangeNotifier {
  final MqttService _mqttService = MqttService();
  
  LampStatus _status = LampStatus();
  SensorData _sensorData = SensorData();
  bool _isConnected = false;

  LampStatus get status => _status;
  SensorData get sensorData => _sensorData;
  bool get isConnected => _isConnected;

  LampProvider() {
    _mqttService.onStatusReceived = (status) {
      _status = status;
      notifyListeners();
    };

    _mqttService.onSensorReceived = (sensor) {
      _sensorData = sensor;
      notifyListeners();
    };

    _mqttService.onConnectionChanged = (connected) {
      _isConnected = connected;
      notifyListeners();
    };

    // Auto-connect saat init
    _init();
  }

  Future<void> _init() async {
    await _mqttService.init();
  }

  void reconnect() {
    _mqttService.connect();
  }

  void disconnect() {
    _mqttService.disconnect();
  }

  void setMode(String mode) {
    _mqttService.setMode(mode);
  }

  void setBrightness(int value) {
    _mqttService.setBrightness(value);
  }

  void setRelay(bool state) {
    _mqttService.setRelay(state);
  }

  void setThreshold(int threshold) {
    _mqttService.setThreshold(threshold);
  }

  void calibrate(String action) {
    _mqttService.calibrate(action);
  }
}
