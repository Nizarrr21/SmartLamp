import 'package:flutter/material.dart';
import '../models/schedule.dart';
import '../services/schedule_service.dart';

// Extension untuk format TimeOfDay
extension TimeOfDayExtension on TimeOfDay {
  String formatTime() {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final ScheduleService _scheduleService = ScheduleService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Otomatis'),
      ),
      body: FutureBuilder(
        future: _scheduleService.loadSchedules(),
        builder: (context, snapshot) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildInfoCard(),
              const SizedBox(height: 16),
              ..._scheduleService.schedules.map((schedule) {
                return _buildScheduleCard(schedule);
              }).toList(),
              if (_scheduleService.schedules.isEmpty)
                _buildEmptyState(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddScheduleDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Jadwal'),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Atur jadwal untuk mengontrol lampu secara otomatis',
                style: TextStyle(color: Colors.blue[900]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(Schedule schedule) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: schedule.enabled ? Colors.amber : Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getActionIcon(schedule.action),
            color: schedule.enabled ? Colors.black : Colors.grey[600],
          ),
        ),
        title: Text(
          schedule.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  schedule.time.formatTime(),
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(width: 12),
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    schedule.daysString,
                    style: TextStyle(color: Colors.grey[600]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _getActionText(schedule),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: schedule.enabled,
              onChanged: (value) {
                setState(() {
                  _scheduleService.toggleSchedule(schedule.id);
                });
              },
            ),
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Hapus', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditScheduleDialog(schedule);
                } else if (value == 'delete') {
                  _confirmDelete(schedule);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada jadwal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tekan tombol + untuk menambah jadwal baru',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'on':
        return Icons.lightbulb;
      case 'off':
        return Icons.lightbulb_outline;
      case 'auto':
        return Icons.auto_mode;
      default:
        return Icons.tune;
    }
  }

  String _getActionText(Schedule schedule) {
    switch (schedule.action) {
      case 'on':
        return 'Nyalakan lampu penuh';
      case 'off':
        return 'Matikan lampu';
      case 'auto':
        return 'Mode otomatis';
      case 'manual':
        return 'PWM: ${schedule.pwmValue}';
      default:
        return '';
    }
  }

  void _showAddScheduleDialog() {
    _showScheduleDialog(null);
  }

  void _showEditScheduleDialog(Schedule schedule) {
    _showScheduleDialog(schedule);
  }

  void _showScheduleDialog(Schedule? schedule) {
    final isEdit = schedule != null;
    final nameController = TextEditingController(text: schedule?.name ?? '');
    TimeOfDay selectedTime = schedule?.time ?? TimeOfDay(hour: 18, minute: 0);
    List<int> selectedDays = schedule?.days ?? [1, 2, 3, 4, 5, 6, 7];
    String selectedAction = schedule?.action ?? 'on';
    int pwmValue = schedule?.pwmValue ?? 128;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Jadwal' : 'Tambah Jadwal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Jadwal',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Waktu'),
                  subtitle: Text(selectedTime.formatTime()),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (time != null) {
                      setDialogState(() {
                        selectedTime = time;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                const Text('Hari', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (int i = 1; i <= 7; i++)
                      FilterChip(
                        label: Text(['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][i - 1]),
                        selected: selectedDays.contains(i),
                        onSelected: (selected) {
                          setDialogState(() {
                            if (selected) {
                              selectedDays.add(i);
                            } else {
                              selectedDays.remove(i);
                            }
                            selectedDays.sort();
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Aksi', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedAction,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'on', child: Text('Nyalakan Lampu')),
                    DropdownMenuItem(value: 'off', child: Text('Matikan Lampu')),
                    DropdownMenuItem(value: 'auto', child: Text('Mode Otomatis')),
                    DropdownMenuItem(value: 'manual', child: Text('PWM Manual')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      selectedAction = value!;
                    });
                  },
                ),
                if (selectedAction == 'manual') ...[
                  const SizedBox(height: 16),
                  Text('PWM Value: $pwmValue'),
                  Slider(
                    value: pwmValue.toDouble(),
                    min: 0,
                    max: 255,
                    divisions: 51,
                    label: pwmValue.toString(),
                    onChanged: (value) {
                      setDialogState(() {
                        pwmValue = value.toInt();
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty || selectedDays.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Harap isi semua field')),
                  );
                  return;
                }

                final newSchedule = Schedule(
                  id: schedule?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  time: selectedTime,
                  enabled: schedule?.enabled ?? true,
                  days: selectedDays,
                  action: selectedAction,
                  pwmValue: selectedAction == 'manual' ? pwmValue : null,
                );

                setState(() {
                  if (isEdit) {
                    _scheduleService.updateSchedule(newSchedule);
                  } else {
                    _scheduleService.addSchedule(newSchedule);
                  }
                });

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isEdit ? 'Jadwal berhasil diupdate' : 'Jadwal berhasil ditambahkan'),
                  ),
                );
              },
              child: Text(isEdit ? 'Update' : 'Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Schedule schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: Text('Apakah Anda yakin ingin menghapus jadwal "${schedule.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _scheduleService.deleteSchedule(schedule.id);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Jadwal berhasil dihapus')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
