import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/appointment_model.dart';

class AppointmentHistoryScreen extends StatefulWidget {
  const AppointmentHistoryScreen({super.key});

  @override
  State<AppointmentHistoryScreen> createState() =>
      _AppointmentHistoryScreenState();
}

class _AppointmentHistoryScreenState extends State<AppointmentHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Load dữ liệu khi vào màn hình
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<AppointmentProvider>().fetchAppointmentsByUser(userId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appointments = context.watch<AppointmentProvider>().appointments;

    // Lọc danh sách theo trạng thái
    // Status: 0=Chờ duyệt, 1=Đã xác nhận (Sắp tới), 2=Hoàn thành, 3=Đã hủy
    final upcoming = appointments
        .where((a) => a.status == 0 || a.status == 1)
        .toList();
    final completed = appointments.where((a) => a.status == 2).toList();
    final cancelled = appointments.where((a) => a.status == 3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch hẹn của tôi"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Sắp tới"),
            Tab(text: "Hoàn thành"),
            Tab(text: "Đã hủy"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(upcoming, isUpcoming: true),
          _buildList(completed),
          _buildList(cancelled),
        ],
      ),
    );
  }

  Widget _buildList(List<Appointment> list, {bool isUpcoming = false}) {
    if (list.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month_outlined, size: 50, color: Colors.grey),
            SizedBox(height: 10),
            Text("Chưa có lịch hẹn nào"),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "BS. ${item.doctorName}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    _buildStatusChip(item.status),
                  ],
                ),
                const Divider(),
                _buildInfoRow(
                  Icons.calendar_today,
                  item.date,
                ), // Date string format: yyyy-MM-dd HH:mm
                const SizedBox(height: 5),
                _buildInfoRow(Icons.medical_services, item.service),
                const SizedBox(height: 5),
                _buildInfoRow(Icons.qr_code, "Mã: ${item.code}"),

                if (isUpcoming) ...[
                  const Divider(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: () => _confirmCancel(context, item),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text("Hủy lịch"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }

  Widget _buildStatusChip(int status) {
    String label = "";
    Color color = Colors.grey;

    switch (status) {
      case 0:
        label = "Chờ duyệt";
        color = Colors.orange;
        break;
      case 1:
        label = "Đã xác nhận";
        color = Colors.blue;
        break;
      case 2:
        label = "Hoàn thành";
        color = Colors.green;
        break;
      case 3:
        label = "Đã hủy";
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _confirmCancel(BuildContext context, Appointment apt) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hủy lịch hẹn?"),
        content: const Text("Bạn có chắc chắn muốn hủy lịch hẹn này không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Không"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              // Gọi Provider để cập nhật status thành 3 (Đã hủy)
              final userId = context.read<AuthProvider>().currentUser?.id;
              if (userId != null && apt.id != null) {
                await context.read<AppointmentProvider>().cancelBooking(
                  apt.id!,
                  userId,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Đã hủy lịch hẹn.")),
                  );
                }
              }
            },
            child: const Text("Hủy ngay"),
          ),
        ],
      ),
    );
  }
}
