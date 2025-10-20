import 'package:flutter/material.dart' show TimeOfDay;

class Schedule {
  String id;
  String name;
  TimeOfDay time;
  bool enabled;
  List<int> days; // 1=Monday, 7=Sunday
  String action; // "on", "off", "auto"
  int? pwmValue; // For manual control

  Schedule({
    required this.id,
    required this.name,
    required this.time,
    this.enabled = true,
    required this.days,
    required this.action,
    this.pwmValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'time': '${time.hour}:${time.minute}',
      'enabled': enabled,
      'days': days,
      'action': action,
      'pwmValue': pwmValue,
    };
  }

  factory Schedule.fromJson(Map<String, dynamic> json) {
    final timeParts = (json['time'] as String).split(':');
    return Schedule(
      id: json['id'],
      name: json['name'],
      time: TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      ),
      enabled: json['enabled'] ?? true,
      days: List<int>.from(json['days']),
      action: json['action'],
      pwmValue: json['pwmValue'],
    );
  }

  String get daysString {
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    if (days.length == 7) return 'Setiap Hari';
    if (days.length == 5 && days.contains(1) && days.contains(5)) {
      return 'Hari Kerja';
    }
    return days.map((d) => dayNames[d - 1]).join(', ');
  }
}
