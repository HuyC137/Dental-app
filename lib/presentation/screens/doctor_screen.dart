import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/appointment_model.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class DoctorScreen extends StatefulWidget {
  const DoctorScreen({super.key});

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadData(); // Tải dữ liệu ban đầu

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  // Hàm tải dữ liệu dùng chung để đảm bảo UI luôn mới nhất
  void _loadData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      context.read<AppointmentProvider>().fetchDoctorAppointments(user.id!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMedicalRecordDialog(BuildContext context, Appointment apt) {
    final diagnosisController = TextEditingController(text: apt.diagnosis);
    final prescriptionController = TextEditingController(
      text: apt.prescription,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Khám bệnh: ${apt.patientName}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diagnosisController,
                decoration: const InputDecoration(
                  labelText: 'Chẩn đoán / Kết luận',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_ind),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: prescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Đơn thuốc / Hướng dẫn',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medication),
                ),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (diagnosisController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Vui lòng nhập chẩn đoán!")),
                );
                return;
              }

              await context.read<AppointmentProvider>().completeAppointment(
                id: apt.id!,
                diagnosis: diagnosisController.text,
                prescription: prescriptionController.text,
              );

              _loadData(); // Cập nhật ngay lập tức sau khi hoàn thành
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text('Lưu & Hoàn thành'),
          ),
        ],
      ),
    );
  }

  void _onCancelByDoctor(BuildContext context, Appointment apt) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận hủy'),
        content: Text(
          'Bạn có chắc chắn muốn hủy lịch khám của bệnh nhân ${apt.patientName} không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Quay lại'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final user = context.read<AuthProvider>().currentUser;
              if (user != null && user.id != null) {
                // Gọi hàm cancel và chờ hoàn tất
                await context.read<AppointmentProvider>().cancelBooking(
                  apt,
                  user.id!.toString(),
                );

                _loadData(); // Cập nhật UI ngay lập tức sau khi hủy

                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("❌ Đã hủy lịch và cập nhật trạng thái!"),
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Hủy lịch',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _onLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bác sĩ có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text(
              'Đăng xuất',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;
    final provider = context.watch<AppointmentProvider>();
    List<Appointment> mySchedule = List.from(provider.appointments);
    mySchedule.sort((a, b) => b.date.compareTo(a.date));
    final filteredSchedule = mySchedule.where((apt) {
      final nameLower = apt.patientName.toLowerCase();
      final codeLower = (apt.code ?? "").toLowerCase();
      return nameLower.contains(_searchQuery) ||
          codeLower.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Danh sách lịch khám'),
            if (user != null)
              Text(
                'BS. ${user.fullName ?? ""}',
                style: const TextStyle(fontSize: 14),
              ),
          ],
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ), // Nút làm mới nhanh
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _onLogout(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.teal.shade50,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Tìm bệnh nhân hoặc mã hồ sơ...",
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ),

          // Danh sách hiển thị
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    // Vuốt để làm mới
                    onRefresh: () async => _loadData(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: filteredSchedule.length,
                      itemBuilder: (ctx, index) {
                        final apt = filteredSchedule[index];

                        // Logic hiển thị màu sắc dựa trên status
                        Color cardColor = Colors.white;
                        String statusLabel = "Chờ duyệt";
                        Color statusColor = Colors.grey;

                        if (apt.status == 1) {
                          cardColor = Colors.teal.shade50;
                          statusLabel = "Lịch mới";
                          statusColor = Colors.teal;
                        } else if (apt.status == 3) {
                          cardColor = Colors.green.shade50;
                          statusLabel = "Đã hoàn thành";
                          statusColor = Colors.green;
                        } else if (apt.status == 2) {
                          cardColor = Colors.red.shade50;
                          statusLabel = "Đã hủy";
                          statusColor = Colors.red;
                        }

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 12),
                          color: cardColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: statusColor.withOpacity(0.3),
                            ),
                          ),
                          child: InkWell(
                            onTap: () {
                              if (apt.status == 1 || apt.status == 3) {
                                _showMedicalRecordDialog(context, apt);
                              }
                            },
                            onLongPress: () {
                              if (apt.status == 1) {
                                _onCancelByDoctor(
                                  context,
                                  apt,
                                ); // Chỉ hủy lịch mới
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time_filled,
                                            color: statusColor,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            apt.date,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          statusLabel,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundColor: statusColor.withOpacity(
                                        0.2,
                                      ),
                                      child: Icon(
                                        Icons.person,
                                        color: statusColor,
                                      ),
                                    ),
                                    title: Text(
                                      apt.patientName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Dịch vụ: ${apt.service}\nMã: ${apt.code}",
                                    ),
                                    trailing: apt.status == 3
                                        ? const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 32,
                                          )
                                        : null,
                                  ),
                                  if (apt.status == 3) ...[
                                    const Divider(),
                                    const Text(
                                      "📝 Chẩn đoán:",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(apt.diagnosis ?? "Chưa nhập"),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
