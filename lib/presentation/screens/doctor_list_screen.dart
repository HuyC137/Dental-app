import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:intl/intl.dart';

import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/doctor_model.dart';
import '../../data/models/appointment_model.dart';
import 'doctor_reviews_screen.dart'; // Giữ lại nếu bạn có màn hình review chi tiết

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  String? _selectedSpecialty;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Màu chủ đạo
  final Color _primaryColor = const Color(0xFF1CBFA8);
  final Color _accentColor = const Color(0xFF0E8C7F);
  final Color _bgColor = const Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProvider>().fetchDoctors();
    });
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showBookingDialog(BuildContext context, Doctor preSelectedDoctor) {
    final nameController = TextEditingController();
    final serviceController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    final user = context.read<AuthProvider>().currentUser;
    final appointmentProvider = context.read<AppointmentProvider>();

    if (user != null) {
      nameController.text = user.fullName ?? user.username;
    }

    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
    timeController.text =
        "${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}";

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.calendar_month, color: _primaryColor),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Đặt lịch khám',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Thông tin bác sĩ (Read-only Card)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blueGrey[100]!),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: NetworkImage(
                            preSelectedDoctor.imageUrl ?? "",
                          ),
                          onBackgroundImageError: (_, __) {},
                          backgroundColor: Colors.grey[300],
                          child: preSelectedDoctor.imageUrl == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                preSelectedDoctor.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                preSelectedDoctor.specialty,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                              Text(
                                "Phí: ${appointmentProvider.formatVND(preSelectedDoctor.serviceFee)}",
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildDialogInput(
                    nameController,
                    'Tên bệnh nhân',
                    Icons.person,
                  ),
                  const SizedBox(height: 12),
                  _buildDialogInput(
                    serviceController,
                    'Dịch vụ / Triệu chứng',
                    Icons.medical_services,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDialogInput(
                          dateController,
                          'Ngày',
                          Icons.calendar_today,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2030),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    primaryColor: _primaryColor,
                                    colorScheme: ColorScheme.light(
                                      primary: _primaryColor,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                selectedDate = picked;
                                dateController.text = DateFormat(
                                  'yyyy-MM-dd',
                                ).format(picked);
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDialogInput(
                          timeController,
                          'Giờ',
                          Icons.access_time,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: selectedTime,
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    primaryColor: _primaryColor,
                                    colorScheme: ColorScheme.light(
                                      primary: _primaryColor,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                selectedTime = picked;
                                timeController.text =
                                    "${picked.hour}:${picked.minute.toString().padLeft(2, '0')}";
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      serviceController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vui lòng nhập đủ thông tin'),
                      ),
                    );
                    return;
                  }
                  if (user == null || user.id == null) return;

                  String fullDateTime =
                      "${dateController.text} ${timeController.text}";
                  bool isAvailable = await appointmentProvider
                      .checkAvailability(preSelectedDoctor.id!, fullDateTime);

                  if (!isAvailable) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Bác sĩ đã kín lịch vào giờ này.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }

                  String inputString =
                      "$fullDateTime-${preSelectedDoctor.id}-${DateTime.now().millisecondsSinceEpoch}";
                  var digest = sha256.convert(utf8.encode(inputString));
                  final String generatedCode =
                      "NK-${digest.toString().substring(0, 8).toUpperCase()}";

                  final newApt = Appointment(
                    patientName: nameController.text,
                    date: fullDateTime,
                    service: serviceController.text,
                    doctorName: preSelectedDoctor.name,
                    doctorId: preSelectedDoctor.id,
                    code: generatedCode,
                    status: 1,
                    userId: user.id,
                    fee: preSelectedDoctor.serviceFee,
                  );

                  await appointmentProvider.addBooking(
                    newApt,
                    user.id!,
                    preSelectedDoctor.serviceFee,
                  );

                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ Đặt lịch thành công!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                child: const Text(
                  'Xác nhận',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Widget Input cho Dialog
  Widget _buildDialogInput(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        isDense: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allDoctors = context.watch<AppointmentProvider>().doctors;
    // Lấy danh sách chuyên khoa duy nhất
    final Set<String> specialtySet = allDoctors.map((d) => d.specialty).toSet();
    final List<String> specialties = ["Tất cả", ...specialtySet];

    final filteredDoctors = allDoctors.where((d) {
      final matchesSpecialty =
          _selectedSpecialty == null ||
          _selectedSpecialty == "Tất cả" ||
          d.specialty == _selectedSpecialty;
      final matchesSearch =
          d.name.toLowerCase().contains(_searchQuery) ||
          d.specialty.toLowerCase().contains(_searchQuery);
      return matchesSpecialty && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text(
          "Đội ngũ Chuyên gia",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: _primaryColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // 1. Header Search & Filter Container
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: _accentColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Tìm bác sĩ, chuyên khoa...",
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Filter Chips (Horizontal Scroll)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: specialties.map((spec) {
                      final isSelected =
                          (_selectedSpecialty == spec) ||
                          (_selectedSpecialty == null && spec == "Tất cả");
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(spec),
                          selected: isSelected,
                          selectedColor: Colors.white,
                          backgroundColor: _accentColor.withOpacity(0.4),
                          labelStyle: TextStyle(
                            color: isSelected ? _primaryColor : Colors.white,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                            ),
                          ),
                          onSelected: (bool selected) {
                            setState(() {
                              _selectedSpecialty = (spec == "Tất cả")
                                  ? null
                                  : spec;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // 2. Doctor List
          Expanded(
            child: filteredDoctors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Không tìm thấy bác sĩ nào",
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredDoctors.length,
                    itemBuilder: (context, index) =>
                        _buildDoctorCard(context, filteredDoctors[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(BuildContext context, Doctor doctor) {
    final provider = context.read<AppointmentProvider>();
    // Hàm check URL
    bool isValidUrl(String? url) =>
        url != null &&
        url.isNotEmpty &&
        (Uri.tryParse(url)?.hasAbsolutePath ?? false);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[100],
                    image: isValidUrl(doctor.imageUrl)
                        ? DecorationImage(
                            image: NetworkImage(doctor.imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: !isValidUrl(doctor.imageUrl)
                      ? Icon(
                          Icons.person,
                          size: 40,
                          color: _primaryColor.withOpacity(0.5),
                        )
                      : null,
                ),
                const SizedBox(width: 16),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          doctor.specialty,
                          style: TextStyle(
                            color: _primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${doctor.rating.toStringAsFixed(1)} (${doctor.reviewCount} đánh giá)",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        provider.formatVND(doctor.serviceFee),
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action Buttons Divider
          const Divider(height: 1, thickness: 0.5),

          // Buttons
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    // Chuyển sang màn hình review chi tiết (nếu có)
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DoctorReviewsScreen(doctor: doctor),
                      ),
                    );
                  },
                  child: Text(
                    "Xem đánh giá",
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
              ),
              Container(
                width: 0.5,
                height: 30,
                color: Colors.grey[300],
              ), // Separator
              Expanded(
                child: TextButton(
                  onPressed: () => _showBookingDialog(context, doctor),
                  child: Text(
                    "ĐẶT LỊCH",
                    style: TextStyle(
                      color: _primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
