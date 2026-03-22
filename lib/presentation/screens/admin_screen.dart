import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/doctor_model.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardTab(),
    const DoctorManagementTab(),
    const UserManagementTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn rời khỏi hệ thống quản trị?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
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

  void _showAddDoctorDialog() {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final nameController = TextEditingController();
    final specialtyController = TextEditingController();
    final imageController = TextEditingController();
    final descController = TextEditingController();
    final feeController = TextEditingController(text: "200000");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: const [
            Icon(Icons.add_moderator, color: Colors.teal),
            SizedBox(width: 10),
            Text('Tạo tài khoản Bác sĩ'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Tài khoản',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const Divider(height: 30),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ tên Bác sĩ',
                  prefixIcon: Icon(Icons.badge),
                ),
              ),
              TextField(
                controller: specialtyController,
                decoration: const InputDecoration(
                  labelText: 'Chuyên khoa (VD: Chỉnh nha)',
                  prefixIcon: Icon(Icons.medical_services),
                ),
              ),
              TextField(
                controller: feeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Phí khám (VNĐ)',
                  prefixIcon: Icon(Icons.payments),
                ),
              ),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(
                  labelText: 'Link Ảnh',
                  prefixIcon: Icon(Icons.image),
                ),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Mô tả',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              bool success = await context.read<AuthProvider>().registerDoctor(
                usernameController.text.trim(),
                passwordController.text.trim(),
                nameController.text.trim(),
                specialtyController.text.trim(),
                descController.text.trim(),
                serviceFee: int.tryParse(feeController.text) ?? 0,
              );
              if (success && mounted) {
                Navigator.pop(ctx);
                context.read<AppointmentProvider>().fetchDoctors();
              }
            },
            child: const Text(
              'Xác nhận tạo',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Màu nền sáng y tế
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Nha Khoa Dental-App Admin',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        backgroundColor: const Color(
          0xFF006494,
        ), // Xanh dương đậm chuyên nghiệp
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            onPressed: () => _onLogout(context),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: _showAddDoctorDialog,
              backgroundColor: const Color(0xFF247BA0),
              icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
              label: const Text(
                "Thêm Bác sĩ",
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: 'Thống kê',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medication_outlined),
              activeIcon: Icon(Icons.medication),
              label: 'Bác sĩ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Người dùng',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFF006494),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}

// ==========================================
// TAB 1: THỐNG KÊ (DENTAL DASHBOARD)
// ==========================================
class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});
  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProvider>().fetchAllForAdmin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    final allList = provider.adminAppointments;

    int pending = allList.where((a) => a.status == 0).length;
    int approved = allList.where((a) => a.status == 1).length;
    int completed = allList.where((a) => a.status == 3).length;
    int cancelled = allList.where((a) => a.status == 2).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tổng quan phòng khám",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF13293D),
            ),
          ),
          const SizedBox(height: 20),

          // Thẻ doanh thu kiểu Gradient
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF006494), Color(0xFF247BA0)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "TỔNG DOANH THU THỰC TẾ",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  provider.formatVND(provider.totalRevenue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Dựa trên các ca khám đã hoàn thành",
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
          const Text(
            "Trạng thái lịch đặt",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF13293D),
            ),
          ),
          const SizedBox(height: 15),

          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [
              _buildStatCard(
                "Chờ duyệt",
                pending,
                Colors.orange,
                Icons.hourglass_empty,
              ),
              _buildStatCard(
                "Sắp khám",
                approved,
                Colors.blue,
                Icons.calendar_today,
              ),
              _buildStatCard(
                "Hoàn thành",
                completed,
                Colors.green,
                Icons.check_circle_outline,
              ),
              _buildStatCard(
                "Đã hủy",
                cancelled,
                Colors.redAccent,
                Icons.cancel_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 2: QUẢN LÝ BÁC SĨ (DANH SÁCH CHUYÊN GIA)
// ==========================================
class DoctorManagementTab extends StatelessWidget {
  const DoctorManagementTab({super.key});

  @override
  Widget build(BuildContext context) {
    final doctors = context.watch<AppointmentProvider>().doctors;
    final provider = context.read<AppointmentProvider>();

    return doctors.isEmpty
        ? const Center(child: Text("Chưa có bác sĩ nào trong danh sách"))
        : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            itemCount: doctors.length,
            itemBuilder: (ctx, index) {
              final doc = doctors[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.blue.shade50,
                      image: (doc.imageUrl != null && doc.imageUrl!.isNotEmpty)
                          ? DecorationImage(
                              image: NetworkImage(doc.imageUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: (doc.imageUrl == null || doc.imageUrl!.isEmpty)
                        ? const Icon(Icons.person, size: 30, color: Colors.blue)
                        : null,
                  ),
                  title: Text(
                    doc.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.specialty,
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Phí: ${provider.formatVND(doc.serviceFee)}",
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_note,
                          color: Colors.blueGrey,
                        ),
                        onPressed: () => _showEditDoctorDialog(context, doc),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _confirmDeleteDoctor(context, doc),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  // (Giữ các hàm _showEditDoctorDialog và _confirmDeleteDoctor từ code cũ của bạn)
  void _confirmDeleteDoctor(BuildContext context, Doctor doctor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa nhân sự'),
        content: Text(
          'Hệ thống sẽ xóa toàn bộ dữ liệu của Bác sĩ ${doctor.name}. Tiếp tục?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await context.read<AuthProvider>().deleteUser(
                doctor.id.toString(),
              );
              if (context.mounted) {
                Navigator.pop(ctx);
                context.read<AppointmentProvider>().fetchDoctors();
              }
            },
            child: const Text(
              'Xác nhận xóa',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDoctorDialog(BuildContext context, Doctor doctor) {
    final nameController = TextEditingController(text: doctor.name);
    final specialtyController = TextEditingController(text: doctor.specialty);
    final feeController = TextEditingController(
      text: doctor.serviceFee.toString(),
    );
    final imageController = TextEditingController(text: doctor.imageUrl);
    final descController = TextEditingController(text: doctor.description);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cập nhật hồ sơ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
                controller: specialtyController,
                decoration: const InputDecoration(labelText: 'Chuyên khoa'),
              ),
              TextField(
                controller: feeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Phí khám'),
              ),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(labelText: 'Ảnh URL'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 2,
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
            onPressed: () async {
              final updatedDoc = doctor.copyWith(
                name: nameController.text,
                specialty: specialtyController.text,
                serviceFee: int.tryParse(feeController.text) ?? 0,
                imageUrl: imageController.text,
                description: descController.text,
              );
              await context.read<AppointmentProvider>().updateDoctor(
                updatedDoc,
              );
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text('Lưu thay đổi'),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 3: QUẢN LÝ NGƯỜI DÙNG (BỆNH NHÂN)
// ==========================================
class UserManagementTab extends StatefulWidget {
  const UserManagementTab({super.key});
  @override
  State<UserManagementTab> createState() => _UserManagementTabState();
}

class _UserManagementTabState extends State<UserManagementTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().fetchAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final users = context.watch<AuthProvider>().users;
    final currentUser = context.read<AuthProvider>().currentUser;

    return ListView.builder(
      itemCount: users.length,
      padding: const EdgeInsets.all(15),
      itemBuilder: (ctx, index) {
        final user = users[index];
        bool isMe = currentUser?.id == user.id;

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: user.role == 'Admin'
                  ? Colors.red
                  : (user.role == 'Doctor'
                        ? Colors.teal
                        : const Color(0xFF006494)),
              child: Icon(
                user.role == 'Admin'
                    ? Icons.shield
                    : (user.role == 'Doctor'
                          ? Icons.medical_information
                          : Icons.person),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              user.fullName ?? user.username,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Vai trò: ${user.role}",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            trailing: isMe
                ? const Chip(
                    label: Text("TÔI"),
                    backgroundColor: Colors.black12,
                  )
                : IconButton(
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => _confirmDeleteUser(
                      context,
                      user.id.toString(),
                      user.username,
                    ),
                  ),
          ),
        );
      },
    );
  }

  void _confirmDeleteUser(
    BuildContext context,
    String userId,
    String userName,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa tài khoản'),
        content: Text(
          'Xóa tài khoản "$userName"? Người dùng này sẽ không thể đăng nhập.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Quay lại'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              bool success = await context.read<AuthProvider>().deleteUser(
                userId,
              );
              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? '✅ Đã xóa' : '❌ Lỗi')),
                );
              }
            },
            child: const Text(
              'Xóa ngay',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
