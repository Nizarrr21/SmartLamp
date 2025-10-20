import 'dart:convert';
import 'dart:io';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/lamp_status.dart';

class MqttService {
  static final MqttService _instance = MqttService._internal();
  factory MqttService() => _instance;
  MqttService._internal();

  MqttServerClient? client;
  bool _isConnected = false;

  // Callbacks
  Function(LampStatus)? onStatusReceived;
  Function(SensorData)? onSensorReceived;
  Function(bool)? onConnectionChanged;

  // MQTT Configuration - HARDCODED (sesuai dengan ESP32)
  static const String mqttBroker = 'broker.hivemq.com';
  static const int mqttPort = 1883;
  static const String mqttClientId = 'FlutterApp_SmartLamp'; // HARUS BERBEDA DARI ESP32!

  // Topics - SESUAI DENGAN ESP32
  static const String topicStatus = 'esp32/ldr/status';
  static const String topicControl = 'esp32/ldr/control';
  static const String topicSensor = 'esp32/ldr/sensor';
  static const String topicCalibrate = 'esp32/ldr/calibrate';

  bool get isConnected => _isConnected;

  // Auto-connect saat init
  Future<void> init() async {
    await connect();
  }

  Future<bool> connect() async {
    try {
      print('🔌 Connecting to MQTT broker: $mqttBroker:$mqttPort');
      
      // Disconnect existing connection
      if (client != null) {
        client!.disconnect();
      }

      client = MqttServerClient.withPort(mqttBroker, mqttClientId, mqttPort);
      client!.logging(on: true);
      client!.keepAlivePeriod = 60;
      client!.autoReconnect = true;
      client!.onDisconnected = _onDisconnected;
      client!.onConnected = _onConnected;
      client!.onAutoReconnect = _onAutoReconnect;
      client!.onAutoReconnected = _onAutoReconnected;
      
      // Set connection timeout
      client!.connectTimeoutPeriod = 5000; // 5 seconds

      final connMessage = MqttConnectMessage()
          .withClientIdentifier(mqttClientId)
          .withWillTopic('will') 
          .withWillMessage('Client $mqttClientId disconnected')
          .startClean()
          .withWillQos(MqttQos.atLeastOnce);
      
      client!.connectionMessage = connMessage;

      print('🔄 Attempting connection...');
      await client!.connect();

      if (client!.connectionStatus!.state == MqttConnectionState.connected) {
        print('✅ MQTT Connected successfully!');
        _isConnected = true;
        _subscribeToTopics();
        onConnectionChanged?.call(true);
        
        // Listen to messages
        client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
          final MqttPublishMessage message = c[0].payload as MqttPublishMessage;
          final payload = MqttPublishPayload.bytesToStringAsString(
              message.payload.message);
          
          print('📨 Message received on ${c[0].topic}: $payload');
          _handleMessage(c[0].topic, payload);
        });
        
        return true;
      } else {
        print('❌ MQTT Connection failed: ${client!.connectionStatus}');
        _isConnected = false;
        onConnectionChanged?.call(false);
        return false;
      }
    } on NoConnectionException catch (e) {
      print('❌ NoConnectionException: $e');
      _isConnected = false;
      onConnectionChanged?.call(false);
      client?.disconnect();
      return false;
    } on SocketException catch (e) {
      print('❌ SocketException: $e');
      _isConnected = false;
      onConnectionChanged?.call(false);
      client?.disconnect();
      return false;
    } catch (e) {
      print('❌ MQTT Connection error: $e');
      _isConnected = false;
      onConnectionChanged?.call(false);
      client?.disconnect();
      return false;
    }
  }

  void _subscribeToTopics() {
    client?.subscribe(topicStatus, MqttQos.atLeastOnce);
    client?.subscribe(topicSensor, MqttQos.atLeastOnce);
    print('📬 Subscribed to topics: $topicStatus, $topicSensor');
  }

  void _handleMessage(String topic, String payload) {
    try {
      print('🔍 Parsing message from $topic');
      final data = jsonDecode(payload);
      
      if (topic == topicStatus) {
        print('📊 Status update received');
        final status = LampStatus.fromJson(data);
        onStatusReceived?.call(status);
      } else if (topic == topicSensor) {
        print('🌡️ Sensor data received');
        final sensor = SensorData.fromJson(data);
        onSensorReceived?.call(sensor);
      }
    } catch (e) {
      print('❌ Error parsing message: $e');
      print('   Payload: $payload');
    }
  }

  void sendCommand(Map<String, dynamic> command) {
    if (!_isConnected || client == null) {
      print('⚠️ Cannot send command: Not connected');
      return;
    }
    
    final payload = jsonEncode(command);
    final builder = MqttClientPayloadBuilder();
    builder.addString(payload);
    
    print('📤 Sending command to $topicControl: $payload');
    client!.publishMessage(topicControl, MqttQos.atLeastOnce, builder.payload!);
  }

  void setMode(String mode) {
    print('🔧 Setting mode: $mode');
    sendCommand({'mode': mode});
  }

  void setBrightness(int brightness) {
    print('💡 Setting brightness: $brightness');
    sendCommand({'brightness': brightness});
  }

  void setRelay(bool state) {
    print('⚡ Setting relay: ${state ? "ON" : "OFF"}');
    sendCommand({'relay': state});
  }

  void setThreshold(int threshold) {
    print('📏 Setting threshold: $threshold');
    sendCommand({'threshold': threshold});
  }

  void calibrate(String action) {
    final payload = jsonEncode({'action': action});
    final builder = MqttClientPayloadBuilder();
    builder.addString(payload);
    
    print('🎯 Sending calibration: $action');
    client?.publishMessage(
        topicCalibrate, MqttQos.atLeastOnce, builder.payload!);
  }

  void _onConnected() {
    print('✅ MQTT Client connected callback');
    _isConnected = true;
    onConnectionChanged?.call(true);
  }

  void _onDisconnected() {
    print('❌ MQTT Client disconnected callback');
    _isConnected = false;
    onConnectionChanged?.call(false);
  }

  void _onAutoReconnect() {
    print('🔄 MQTT Auto reconnecting...');
  }

  void _onAutoReconnected() {
    print('✅ MQTT Auto reconnected!');
    _isConnected = true;
    _subscribeToTopics();
    onConnectionChanged?.call(true);
  }

  void disconnect() {
    print('👋 Disconnecting from MQTT');
    client?.disconnect();
    _isConnected = false;
  }
}
