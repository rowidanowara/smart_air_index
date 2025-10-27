import 'package:flutter/material.dart';
import 'firebase_service.dart'; // نستدعي ملف الفايربيز

class DevicePage extends StatelessWidget {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService(); // نربط الخدمة

    return Scaffold(
      appBar: AppBar(
        title: const Text("الأجهزة"),
        centerTitle: true,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await firebaseService.addSensorData(); // نرسل البيانات
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("✅ تم إرسال البيانات إلى Firebase")),
            );
          },
          child: const Text("إرسال البيانات إلى Firebase"),
        ),
      ),
    );
  }
}
