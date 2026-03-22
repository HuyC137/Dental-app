import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../data/models/appointment_model.dart';
import '../../data/models/doctor_model.dart';
import '../../data/models/review_model.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'doctor_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Màu chủ đạo (Đồng bộ với Login)
  final Color _primaryColor = const Color(0xFF1CBFA8);
  final Color _accentColor = const Color(0xFF0E8C7F);
  final Color _bgColor = const Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AppointmentProvider>();
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.currentUser;

      if (currentUser != null && currentUser.id != null) {
        provider.fetchAppointments(currentUser.id!);
      }
      provider.fetchDoctors();
      _requestPermission();
    });
  }

  void _requestPermission() {
    FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // --- Logic Logout cũ ---
  void _onLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Đăng xuất',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formatDisplayDate(String rawDate) {
    try {
      DateTime parsed = DateFormat("yyyy-MM-dd HH:mm").parse(rawDate);
      return DateFormat("dd/MM/yyyy • HH:mm").format(parsed);
    } catch (e) {
      return rawDate;
    }
  }

  // --- BUILD MAIN UI ---
  @override
  Widget build(BuildContext context) {
    final appointmentProvider = context.watch<AppointmentProvider>();
    final currentUser = context.select((AuthProvider p) => p.currentUser);

    return Scaffold(
      backgroundColor: _bgColor,
      // Custom Floating Action Button đẹp hơn
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primaryColor,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text("Đặt Lịch", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showAddDialog(context),
      ),
      body: Column(
        children: [
          // 1. Custom Header Gradient (Thay thế AppBar mặc định)
          _buildCustomHeader(currentUser),

          // 2. Loading Indicator
          if (appointmentProvider.isLoading)
             LinearProgressIndicator(minHeight: 3, backgroundColor: Colors.white, color: _accentColor),

          // 3. Danh sách lịch hẹn
          Expanded(
            child: appointmentProvider.appointments.isEmpty
                ? _buildEmptyState()
                : _buildList(appointmentProvider.appointments),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomHeader(dynamic currentUser) {
    return Container(
      padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryColor, _accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: _accentColor.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Xin chào,',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentUser?.fullName ?? currentUser?.username ?? 'Khách',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // Avatar nhỏ hoặc icon profile
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[200],
                    child: Icon(Icons.person, color: _primaryColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Thanh tìm kiếm giả (Button)
          GestureDetector(
            onTap: () => showSearch(
              context: context,
              delegate: AppointmentSearchDelegate(),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: const [
                  Icon(Icons.search, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    "Tìm kiếm lịch khám, dịch vụ...",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Quick Actions Row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildHeaderAction(Icons.people_alt, "Bác sĩ", () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorListScreen()));
              }),
              const SizedBox(width: 15),
              _buildHeaderAction(Icons.logout, "Đăng xuất", () => _onLogout(context)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildHeaderAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
            ),
            child: Icon(Icons.calendar_today_rounded, size: 60, color: Colors.grey[300]),
          ),
          const SizedBox(height: 20),
          Text(
            'Chưa có lịch khám nào',
            style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 5),
          Text(
            'Nhấn nút + để đặt lịch ngay',
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Appointment> list) {
    final provider = context.read<AppointmentProvider>();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final apt = list[index];
        return _buildAppointmentCard(apt, provider);
      },
    );
  }

  // --- WIDGET CARD LỊCH HẸN MỚI ---
  Widget _buildAppointmentCard(Appointment apt, AppointmentProvider provider) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (apt.status) {
      case 1: // Đặt thành công
        statusColor = Colors.blue;
        statusText = 'Sắp tới';
        statusIcon = Icons.access_time_filled;
        break;
      case 3: // Đã khám xong
        statusColor = Colors.green;
        statusText = 'Hoàn thành';
        statusIcon = Icons.check_circle;
        break;
      case 2: // Đã hủy
        statusColor = Colors.red;
        statusText = 'Đã hủy';
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.orange;
        statusText = 'Chờ duyệt';
        statusIcon = Icons.hourglass_top;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header của Card (Dịch vụ + Giá + Menu)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 10, 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.medical_services_rounded, color: statusColor),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        apt.service,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        provider.formatVND(apt.fee),
                        style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                if (apt.status == 0 || apt.status == 1)
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    onPressed: () => _showActionSheet(context, apt),
                  )
                else
                   const Padding(
                     padding: EdgeInsets.all(12.0),
                     child: Icon(Icons.lock_outline, size: 20, color: Colors.grey),
                   )
              ],
            ),
          ),
          
          const Divider(height: 1),

          // Body của Card (Thông tin chi tiết)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Column(
              children: [
                _buildInfoRow(Icons.calendar_month, _formatDisplayDate(apt.date)),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.person, "BS. ${apt.doctorName ?? "Chưa chọn"}"),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(statusIcon, size: 16, color: statusColor),
                    const SizedBox(width: 8),
                    Text(
                      statusText,
                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
                
                // Kết quả khám (nếu có)
                if (apt.status == 3) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.teal.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text("📝 Chẩn đoán: ${apt.diagnosis ?? 'Chưa cập nhật'}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                         const SizedBox(height: 4),
                         Text("💊 Thuốc: ${apt.prescription ?? 'Chưa cập nhật'}", style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.amber),
                        foregroundColor: Colors.amber[800],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.star_rate_rounded, size: 18),
                      label: const Text("Đánh giá Bác sĩ"),
                      onPressed: () async {
                        bool reviewed = await provider.hasReviewed(apt.id!);
                        if (context.mounted) {
                          reviewed
                              ? ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bạn đã đánh giá rồi! ⭐")))
                              : _showRatingDialog(context, apt);
                        }
                      },
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
      ],
    );
  }

  // --- DIALOGS & ACTIONS (Logic giữ nguyên, chỉ chỉnh Style) ---

  void _showActionSheet(BuildContext context, Appointment apt) {
    if (apt.status == 3 || apt.status == 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lịch này đã kết thúc hoặc bị hủy!')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Wrap(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
          ),
          ListTile(
            leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.delete_outline, color: Colors.red)),
            title: const Text('Hủy lịch hẹn', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            subtitle: const Text('Hành động này không thể hoàn tác'),
            onTap: () {
              Navigator.pop(ctx);
              _confirmDelete(context, apt);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext mainContext, Appointment apt) {
    showDialog(
      context: mainContext,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Xác nhận hủy'),
        content: const Text('Bạn có chắc chắn muốn hủy lịch khám này không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Không', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () async {
              final user = mainContext.read<AuthProvider>().currentUser;
              if (user != null) {
                await mainContext.read<AppointmentProvider>().cancelBooking(apt, user.id!.toString());
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(mainContext).showSnackBar(const SnackBar(content: Text('Đã hủy lịch hẹn thành công')));
                }
              }
            },
            child: const Text('Hủy Lịch', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    // Logic form giữ nguyên, chỉ bọc style
    final nameController = TextEditingController();
    final serviceController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) nameController.text = user.fullName ?? user.username;

    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
    timeController.text = "${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}";

    final allDoctors = context.read<AppointmentProvider>().doctors;
    final specialties = allDoctors.map((e) => e.specialty).toSet().toList();
    String? selectedSpecialty;
    Doctor? selectedDoctor;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final filteredDoctors = selectedSpecialty == null
              ? allDoctors
              : allDoctors.where((d) => d.specialty == selectedSpecialty).toList();
          
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(children: [Icon(Icons.calendar_today, color: _primaryColor), const SizedBox(width: 10), const Text('Đặt Lịch Mới')]),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDialogTextField(nameController, 'Tên bệnh nhân', Icons.person),
                  const SizedBox(height: 12),
                  _buildDialogTextField(serviceController, 'Dịch vụ cần khám', Icons.medical_services),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDialogTextField(
                          dateController, 'Ngày', Icons.calendar_today,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2030));
                            if (picked != null) {
                              setState(() {
                                selectedDate = picked;
                                dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                              });
                            }
                          }
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDialogTextField(
                          timeController, 'Giờ', Icons.access_time,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showTimePicker(context: context, initialTime: selectedTime);
                            if (picked != null) {
                              setState(() {
                                selectedTime = picked;
                                timeController.text = "${picked.hour}:${picked.minute.toString().padLeft(2, '0')}";
                              });
                            }
                          }
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Lọc Chuyên khoa', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    initialValue: selectedSpecialty,
                    items: [const DropdownMenuItem(value: null, child: Text("Tất cả")), ...specialties.map((s) => DropdownMenuItem(value: s, child: Text(s)))],
                    onChanged: (val) => setState(() { selectedSpecialty = val; selectedDoctor = null; }),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Doctor>(
                    decoration: InputDecoration(
                      labelText: 'Chọn Bác sĩ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    initialValue: selectedDoctor,
                    items: filteredDoctors.map((d) => DropdownMenuItem(value: d, child: Text("${d.name} (${context.read<AppointmentProvider>().formatVND(d.serviceFee)})"))).toList(),
                    onChanged: (val) => setState(() => selectedDoctor = val),
                    hint: const Text("Chọn bác sĩ"),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: () async {
                   // ... Logic Submit cũ giữ nguyên ...
                   if (nameController.text.isEmpty || serviceController.text.isEmpty || selectedDoctor == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập đủ thông tin')));
                    return;
                  }
                  if (user == null) return;

                  String fullDateTime = "${dateController.text} ${timeController.text}";
                  bool isAvailable = await context.read<AppointmentProvider>().checkAvailability(selectedDoctor!.id!, fullDateTime);

                  if (!isAvailable) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bác sĩ đã kín lịch giờ này!'), backgroundColor: Colors.red));
                    }
                    return;
                  }

                  final newApt = Appointment(
                    patientName: nameController.text,
                    date: fullDateTime,
                    service: serviceController.text,
                    doctorName: selectedDoctor!.name,
                    doctorId: selectedDoctor!.id,
                    code: "NK-${DateTime.now().millisecondsSinceEpoch.toString().substring(8).toUpperCase()}",
                    status: 1,
                    userId: user.id,
                    fee: selectedDoctor!.serviceFee,
                  );

                  await context.read<AppointmentProvider>().addBooking(newApt, user.id!, selectedDoctor!.serviceFee);

                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đặt thành công!')));
                  }
                },
                child: const Text('Xác nhận', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDialogTextField(TextEditingController controller, String label, IconData icon, {bool readOnly = false, VoidCallback? onTap}) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  // --- REVIEW DIALOG (Logic giữ nguyên, chỉnh UI) ---
  void _showRatingDialog(BuildContext context, Appointment apt) {
    double ratingValue = 5.0;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Đánh giá Bác sĩ', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Bạn cảm thấy buổi khám thế nào?", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(index < ratingValue ? Icons.star : Icons.star_border, color: Colors.amber, size: 32),
                      onPressed: () => setState(() => ratingValue = index + 1.0),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentController,
                  decoration: InputDecoration(
                    hintText: 'Nhập nhận xét của bạn...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true, fillColor: Colors.grey[50]
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: () async {
                   // ... Logic submit review cũ ...
                   final user = context.read<AuthProvider>().currentUser;
                  if (user == null) return;
                  final review = Review(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    doctorId: apt.doctorId!,
                    userId: user.id!,
                    appointmentId: apt.id!,
                    rating: ratingValue,
                    comment: commentController.text,
                    timestamp: DateTime.now().toString(),
                    reviewerName: user.fullName ?? user.username,
                  );
                  await context.read<AppointmentProvider>().submitReview(review);
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cảm ơn bạn đã đánh giá! ⭐')));
                  }
                },
                child: const Text('Gửi đánh giá', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }
}

// --- SEARCH DELEGATE (Theme lại cho đẹp) ---
class AppointmentSearchDelegate extends SearchDelegate {
  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1CBFA8), // Màu xanh nha khoa
        iconTheme: theme.primaryIconTheme.copyWith(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white60),
        border: InputBorder.none,
      ),
    );
  }

  @override
  String? get searchFieldLabel => 'Tìm tên, mã hoặc dịch vụ...';

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear, color: Colors.white), onPressed: () => query = ''),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back, color: Colors.white),
    onPressed: () => close(context, null),
  );
  
  // ... Logic Search Results giữ nguyên ...
  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final provider = context.read<AppointmentProvider>();
    final results = provider.search(query);
    if (results.isEmpty) return const Center(child: Text('Không tìm thấy kết quả.'));
    
    return ListView.separated(
      padding: const EdgeInsets.all(10),
      itemCount: results.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final apt = results[index];
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.qr_code, color: Colors.teal),
          ),
          title: Text(apt.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text("${apt.code} - ${apt.service}\n📅 ${apt.date}"),
          onTap: () => close(context, null),
        );
      },
    );
  }
}