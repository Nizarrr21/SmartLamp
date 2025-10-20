import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/schedule.dart';
import 'mqtt_service.dart';

class ScheduleService {
  static final ScheduleService _instance = ScheduleService._internal();
  factory ScheduleService() => _instance;
  ScheduleService._internal();

  List<Schedule> _schedules = [];
  Timer? _checkTimer;
  final MqttService _mqttService = MqttService();

  List<Schedule> get schedules => _schedules;

  Future<void> init() async {
    await loadSchedules();
    startScheduleChecker();
  }

  void startScheduleChecker() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkSchedules();
    });
  }

  void _checkSchedules() {
    final now = DateTime.now();
    final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);
    final currentDay = now.weekday; // 1=Monday, 7=Sunday

    for (var schedule in _schedules) {
      if (!schedule.enabled) continue;
      if (!schedule.days.contains(currentDay)) continue;

      // Check if time matches (within 1 minute window)
      if (schedule.time.hour == currentTime.hour &&
          schedule.time.minute == currentTime.minute) {
        _executeSchedule(schedule);
      }
    }
  }

  void _executeSchedule(Schedule schedule) {
    print('Executing schedule: ${schedule.name}');

    switch (schedule.action) {
      case 'on':
        _mqttService.setMode('manual');
        _mqttService.setBrightness(255);
        _mqttService.setRelay(true);
        break;
      case 'off':
        _mqttService.setMode('manual');
        _mqttService.setBrightness(0);
        _mqttService.setRelay(false);
        break;
      case 'auto':
        _mqttService.setMode('auto');
        break;
      case 'manual':
        if (schedule.pwmValue != null) {
          _mqttService.setMode('manual');
          _mqttService.setBrightness(schedule.pwmValue!);
          _mqttService.setRelay(schedule.pwmValue! > 128);
        }
        break;
    }
  }

  Future<void> addSchedule(Schedule schedule) async {
    _schedules.add(schedule);
    await saveSchedules();
  }

  Future<void> updateSchedule(Schedule schedule) async {
    final index = _schedules.indexWhere((s) => s.id == schedule.id);
    if (index != -1) {
      _schedules[index] = schedule;
      await saveSchedules();
    }
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await saveSchedules();
  }

  Future<void> toggleSchedule(String id) async {
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index != -1) {
      _schedules[index].enabled = !_schedules[index].enabled;
      await saveSchedules();
    }
  }

  Future<void> saveSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _schedules.map((s) => s.toJson()).toList();
    await prefs.setString('schedules', jsonEncode(jsonList));
  }

  Future<void> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('schedules');
    if (jsonString != null) {
      final jsonList = jsonDecode(jsonString) as List;
      _schedules = jsonList.map((json) => Schedule.fromJson(json)).toList();
    }
  }

  void dispose() {
    _checkTimer?.cancel();
  }
}
