import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref("Sensors");

  Future<void> addSensorData() async {
    await dbRef.set({
      "MQ131": {"O3_ppm": 12},
      "MQ136": {"SO2_ppm": 8},
      "MQ2": {"Smoke_ppm": 22},
      "MICS6814": {"CO": 0.3, "NO2": 0.1, "NH3": 0.4},
      "PMS5003": {"PM1.0": 15, "PM2.5": 20, "PM10": 35},
      "DHT22": {"Temperature": 27.5, "Humidity": 55},
      "ESP32": {"Status": "Connected"},
      "AQI": 42,
      "Timestamp": DateTime.now().toIso8601String(),
    });

    print("✅ Data added successfully to Firebase!");
  }
}
