import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class RangePage extends StatefulWidget {
  const RangePage({super.key});

  @override
  State<RangePage> createState() => _RangePageState();
}

class _RangePageState extends State<RangePage> {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref("Sensors");
  Map<String, dynamic> sensorData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _listenToSensorUpdates();
  }

  void _listenToSensorUpdates() {
    dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        setState(() {
          sensorData = Map<String, dynamic>.from(data);
          isLoading = false;
        });
      }
    });
  }

  Color getAqiColor(int aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.brown;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("قراءات الحساسات"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (sensorData.containsKey("AQI"))
              Card(
                color: getAqiColor(sensorData["AQI"]),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "مؤشر جودة الهواء (AQI): ${sensorData["AQI"]}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // 🔹 MQ131
            if (sensorData["MQ131"] != null)
              _buildSensorCard("الأوزون (O₃)", sensorData["MQ131"]["O3_ppm"], "ppm"),

            // 🔹 MICS6814
            if (sensorData["MICS6814"] != null) ...[
              _buildSensorCard("أول أكسيد الكربون (CO)", sensorData["MICS6814"]["CO_ppm"], "ppm"),
              _buildSensorCard("ثاني أكسيد النيتروجين (NO₂)", sensorData["MICS6814"]["NO2_ppm"], "ppm"),
              _buildSensorCard("الأمونيا (NH₃)", sensorData["MICS6814"]["NH3_ppm"], "ppm"),
            ],

            // 🔹 MQ136
            if (sensorData["MQ136"] != null)
              _buildSensorCard("ثاني أكسيد الكبريت (SO₂)", sensorData["MQ136"]["SO2_ppm"], "ppm"),

            // 🔹 PMS5003
            if (sensorData["PMS5003"] != null) ...[
              _buildSensorCard("PM2.5", sensorData["PMS5003"]["PM2_5"], "µg/m³"),
              _buildSensorCard("PM10", sensorData["PMS5003"]["PM10"], "µg/m³"),
            ],

            // 🔹 DHT22
            if (sensorData["DHT22"] != null) ...[
              _buildSensorCard("درجة الحرارة", sensorData["DHT22"]["Temperature_C"], "°C"),
              _buildSensorCard("الرطوبة", sensorData["DHT22"]["Humidity_%"], "%"),
            ],

            const SizedBox(height: 20),
            if (sensorData["Timestamp"] != null)
              Text(
                "⏱️ آخر تحديث: ${sensorData["Timestamp"]}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorCard(String title, dynamic value, String unit) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          "$value $unit",
          style: const TextStyle(fontSize: 18, color: Colors.blueAccent),
        ),
      ),
    );
  }
}
