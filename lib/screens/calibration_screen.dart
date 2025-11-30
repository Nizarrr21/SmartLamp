import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import '../providers/lamp_provider.dart';

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({super.key});

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  double _threshold = 500;  // Default threshold untuk ESP8266

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalibrasi Sensor'),
      ),
      body: Consumer<LampProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current LDR Reading Card
                _buildCurrentReadingCard(provider),
                const SizedBox(height: 16),

                // LDR Range Calibration
                _buildLDRCalibrationCard(provider),
                const SizedBox(height: 16),

                // Threshold Settings
                _buildThresholdCard(provider),
                const SizedBox(height: 16),

                // Calibration Guide
                _buildCalibrationGuide(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentReadingCard(LampProvider provider) {
    final sensor = provider.sensorData;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pembacaan Sensor Saat Ini',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Text(
                    '${sensor.ldrRaw}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Raw Value (0-1023)',  // ESP8266 ADC range
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: sensor.ldrRaw / 1023,  // ESP8266 ADC max = 1023
                    minHeight: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getLDRColor(sensor.ldrRaw),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${sensor.ldrPercentage}% Cahaya',  // Persentase cahaya (bukan kecerahan)
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Indikator kondisi cahaya
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getLDRColor(sensor.ldrRaw).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getLDRCondition(sensor.ldrRaw),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _getLDRColor(sensor.ldrRaw),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ESP8266 ADC range: 0-1023
  // LDR tinggi = banyak cahaya, LDR rendah = gelap
  Color _getLDRColor(int value) {
    if (value < 341) return Colors.grey;      // Gelap
    if (value < 682) return Colors.orange;    // Sedang
    return Colors.amber;                       // Terang
  }

  String _getLDRCondition(int value) {
    if (value < 341) return '🌙 Gelap';
    if (value < 682) return '🌤️ Sedang';
    return '☀️ Terang';
  }

  Widget _buildLDRCalibrationCard(LampProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kalibrasi Range LDR',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Min (Gelap):'),
                      Text(
                        '${provider.status.ldrMin}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Max (Terang):'),
                      Text(
                        '${provider.status.ldrMax}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Langkah Kalibrasi:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              '1. Tutup sensor LDR (kondisi gelap)\n'
              '2. Tekan tombol "Set Min"\n'
              '3. Buka sensor LDR (kondisi terang)\n'
              '4. Tekan tombol "Set Max"',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => provider.calibrate('set_min'),
                    icon: const Icon(Icons.dark_mode),
                    label: const Text('Set Min'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => provider.calibrate('set_max'),
                    icon: const Icon(Icons.light_mode),
                    label: const Text('Set Max'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Reset Kalibrasi'),
                      content: const Text(
                        'Apakah Anda yakin ingin mereset kalibrasi ke nilai default?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            provider.calibrate('reset');
                            Navigator.pop(context);
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Reset ke Default'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThresholdCard(LampProvider provider) {
    _threshold = provider.status.threshold.toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengaturan Threshold Relay',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Atur batas untuk mengaktifkan relay',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Threshold (Relay ON jika LDR di ATAS nilai ini)',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            SfSlider(
              min: 0.0,
              max: 1023.0,  // ESP8266 ADC range
              value: _threshold,
              interval: 200,
              showTicks: true,
              showLabels: true,
              enableTooltip: true,
              activeColor: Colors.amber,
              onChanged: (dynamic value) {
                setState(() {
                  _threshold = value;
                });
              },
              onChangeEnd: (dynamic value) {
                provider.setThreshold(value.toInt());
              },
            ),
            Center(
              child: Text(
                'Nilai: ${_threshold.toInt()}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💡 Logika Relay:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '• LDR > Threshold (terang) → Relay ON\n'
                    '• LDR < Threshold (gelap) → Relay OFF',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalibrationGuide() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Panduan Kalibrasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildGuideItem(
              '1',
              'Kalibrasi Range LDR',
              'Tentukan nilai minimum (gelap/tutup sensor) dan maksimum (terang/buka sensor) untuk sensor LDR.',
            ),
            const Divider(height: 24),
            _buildGuideItem(
              '2',
              'Atur Threshold Relay',
              'Relay ON saat LDR > threshold (ada cahaya). Sesuaikan untuk kontrol beban eksternal.',
            ),
            const Divider(height: 24),
            _buildGuideItem(
              '3',
              'Mode Auto - LED Brightness',
              'Di mode auto:\n• LDR tinggi (terang) → LED redup\n• LDR rendah (gelap) → LED terang',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideItem(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.amber,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
