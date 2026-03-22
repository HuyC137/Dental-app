import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TestFirestoreScreen extends StatefulWidget {
  const TestFirestoreScreen({super.key});

  @override
  State<TestFirestoreScreen> createState() => _TestFirestoreScreenState();
}

class _TestFirestoreScreenState extends State<TestFirestoreScreen> {
  String status = "Chưa kết nối";

  Future<void> testConnection() async {
    setState(() => status = "Đang thử kết nối...");

    try {
      // Ghi thử 1 dòng lên Firestore
      await FirebaseFirestore.instance.collection('test_data').add({
        'timestamp': DateTime.now(),
        'message': 'Hello from Flutter!',
      });

      setState(() => status = "✅ THÀNH CÔNG! Đã ghi được dữ liệu.");
    } catch (e) {
      setState(() => status = "❌ THẤT BẠI: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kiểm tra Firestore")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: testConnection,
              child: const Text("Bấm vào đây để Test"),
            ),
          ],
        ),
      ),
    );
  }
}
