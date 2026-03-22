import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/appointment_model.dart';
import '../../data/models/doctor_model.dart';
import '../../core/notification_helper.dart';
import '../../data/models/review_model.dart';

class AppointmentProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Appointment> _appointments = [];
  List<Appointment> _adminAppointments = [];
  List<Doctor> _doctors = [];
  bool _isLoading = false;

  List<Appointment> get appointments => _appointments;
  List<Appointment> get adminAppointments => _adminAppointments;
  List<Doctor> get doctors => _doctors;
  bool get isLoading => _isLoading;

  int get totalRevenue {
    return _adminAppointments
        .where(
          (apt) => apt.status == 3,
        ) // Chỉ tính lịch đã hoàn thành (status = 3)
        .fold(0, (sum, item) => sum + (item.fee));
  }

  List<Review> _doctorReviews = [];
  List<Review> get doctorReviews => _doctorReviews;

  // --- 1. QUẢN LÝ BÁC SĨ (USER & ADMIN) ---

  // Lấy danh sách bác sĩ
  Future<void> fetchDoctors() async {
    try {
      final snapshot = await _firestore.collection('doctors').get();

      _doctors = snapshot.docs
          .map((doc) => Doctor.fromMap(doc.data()))
          .toList();
      notifyListeners();
    } catch (e) {
      print("❌ Lỗi lấy bác sĩ: $e");
    }
  }

  // [MỚI] Thêm Bác sĩ (Dành cho Admin)
  Future<void> addDoctor(Doctor doctor) async {
    _isLoading = true;
    notifyListeners();
    try {
      // Lưu vào Firestore với ID là String (ép kiểu từ int)
      await _firestore
          .collection('doctors')
          .doc(doctor.id.toString())
          .set(doctor.toMap());

      // Load lại danh sách ngay lập tức
      await fetchDoctors();
    } catch (e) {
      print("❌ Lỗi thêm bác sĩ: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  // [MỚI] Cập nhật Bác sĩ (Dành cho Admin)
  Future<void> updateDoctor(Doctor doctor) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestore
          .collection('doctors')
          .doc(doctor.id.toString())
          .update(doctor.toMap());
      await fetchDoctors();
    } catch (e) {
      print("❌ Lỗi cập nhật bác sĩ: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  // [MỚI] Xóa Bác sĩ (Dành cho Admin)
  Future<void> deleteDoctor(int doctorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      // 1. Xóa trong bảng 'doctors'
      await _firestore.collection('doctors').doc(doctorId.toString()).delete();

      // 2. Xóa trong bảng 'users' (để không đăng nhập được nữa)
      await _firestore.collection('users').doc(doctorId.toString()).delete();

      // Load lại danh sách bác sĩ
      await fetchDoctors();
    } catch (e) {
      print("❌ Lỗi xóa bác sĩ: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  // --- 2. QUẢN LÝ LỊCH HẸN (USER) ---
  Future<void> fetchAppointments(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('appointments')
          .where('userId', isEqualTo: userId)
          .get();

      _appointments = snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data()))
          .toList();

      // Sắp xếp: Mới nhất lên đầu
      _appointments.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    } catch (e) {
      print("❌ Lỗi lấy lịch cá nhân: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  String formatVND(int amount) {
    return "${amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}đ";
  }

  // 2. Sửa lại hàm addBooking
  Future<void> addBooking(
    Appointment apt,
    int userId,
    int selectedDoctorFee,
  ) async {
    try {
      int newId = DateTime.now().millisecondsSinceEpoch;

      final newApt = Appointment(
        id: newId,
        patientName: apt.patientName,
        date: apt.date,
        service: apt.service,
        doctorName: apt.doctorName,
        doctorId: apt.doctorId,
        code: apt.code,
        status: 1,
        userId: userId,
        fee: selectedDoctorFee, // [MỚI] Lưu phí khám vào database
      );

      await _firestore
          .collection('appointments')
          .doc(newId.toString())
          .set(newApt.toMap());

      // Cập nhật thông báo có kèm giá tiền
      try {
        await NotificationHelper.showImmediateNotification(
          id: apt.code.hashCode,
          title: "✅ Đặt lịch thành công!",
          body:
              "Lịch khám ${apt.service}. Phí khám: ${formatVND(selectedDoctorFee)}",
        );
      } catch (e) {
        print("Lỗi thông báo: $e");
      }

      await fetchAppointments(userId);
    } catch (e) {
      print("❌ Lỗi đặt lịch: $e");
      rethrow;
    }
  }

  // --- 3. CÁC HÀM XỬ LÝ KHÁC ---

  Future<bool> checkAvailability(
    int doctorId,
    String dateTime, {
    int? excludeId,
  }) async {
    final snapshot = await _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: dateTime)
        .get();

    final activeAppointments = snapshot.docs.where((doc) {
      final data = doc.data();
      return data['status'] != 2; // 2 là đã hủy
    }).toList();

    if (activeAppointments.isEmpty) return true;

    for (var doc in activeAppointments) {
      if (doc['id'] != excludeId) return false;
    }
    return true;
  }

  Future<void> editBooking(Appointment updatedApt, int userId) async {
    try {
      await _firestore
          .collection('appointments')
          .doc(updatedApt.id.toString())
          .update(updatedApt.toMap());
      await fetchAppointments(userId);
    } catch (e) {
      print("❌ Lỗi sửa lịch: $e");
    }
  }

  Future<void> cancelBooking(Appointment apt, String userId) async {
    try {
      // [BỔ SUNG] Chỉ cho phép hủy nếu lịch đang ở trạng thái "Chờ duyệt" (0) hoặc "Lịch mới" (1)
      // Tuyệt đối không chạm vào status 3 (Đã hoàn thành)
      if (apt.status == 3) {
        print("Không thể hủy lịch đã hoàn thành");
        return;
      }

      // Thực hiện cập nhật trạng thái thành 'Đã hủy' (status = 2)
      // thay vì xóa hẳn document để giữ lại lịch sử
      await _firestore.collection('appointments').doc(apt.id.toString()).update(
        {'status': 2},
      );
      int notificationId = apt.code.hashCode;
      await NotificationHelper.cancelNotification(notificationId);

      // Cập nhật lại danh sách local
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  List<Appointment> search(String query) {
    if (query.isEmpty) return _appointments;
    final q = query.toLowerCase();
    return _appointments.where((apt) {
      return apt.patientName.toLowerCase().contains(q) ||
          apt.service.toLowerCase().contains(q) ||
          apt.code.toLowerCase().contains(q);
    }).toList();
  }

  // --- 4. DÀNH CHO ADMIN (QUẢN LÝ LỊCH HẸN) ---
  Future<void> fetchAllForAdmin() async {
    try {
      final snapshot = await _firestore.collection('appointments').get();
      _adminAppointments = snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data()))
          .toList();
      _adminAppointments.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    } catch (e) {
      print("❌ Lỗi Admin fetch: $e");
    }
  }

  Future<void> updateAppointmentStatus(int id, int status) async {
    try {
      await _firestore.collection('appointments').doc(id.toString()).update({
        'status': status,
      });

      // Làm mới dữ liệu admin để cập nhật biểu đồ và doanh thu ngay lập tức
      await fetchAllForAdmin();

      // Nếu trạng thái là hoàn thành, có thể cần load lại danh sách bác sĩ
      // để cập nhật reviewCount hoặc rating mới nhất
      if (status == 3) {
        await fetchDoctors();
      }

      notifyListeners(); // Đảm bảo các listener nhận được thay đổi
    } catch (e) {
      print("❌ Lỗi update status: $e");
      rethrow;
    }
  }

  // --- 5. DÀNH CHO BÁC SĨ (DOCTOR APP) ---
  Future<void> fetchDoctorAppointments(int doctorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId) // Chỉ lấy lịch của bác sĩ này
          .get();

      _appointments = snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data()))
          .toList();

      // Sắp xếp: Lịch chưa hoàn thành lên trước, lịch hôm nay lên trước
      _appointments.sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      print("❌ Lỗi lấy lịch bác sĩ: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> completeAppointment({
    required int id,
    required String diagnosis,
    required String prescription,
  }) async {
    try {
      await _firestore.collection('appointments').doc(id.toString()).update({
        'status': 3,
        'diagnosis': diagnosis,
        'prescription': prescription,
      });
      await fetchAllForAdmin();
    } catch (e) {
      print("❌ Lỗi nhập bệnh án: $e");
    }
  }

  // --- 6. HỆ THỐNG ĐÁNH GIÁ (REVIEWS) ---
  Future<bool> hasReviewed(int appointmentId) async {
    final snap = await _firestore
        .collection('reviews')
        .where('appointmentId', isEqualTo: appointmentId)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<void> submitReview(Review review) async {
    try {
      // A. Lưu review vào collection 'reviews'
      // Lưu ý: review.id là String trong model Review của bạn hay int?
      // Nếu Review model dùng String id thì để nguyên, nếu int thì toString().
      // Giả sử review.id là String theo code cũ:
      await _firestore.collection('reviews').doc(review.id).set(review.toMap());

      // B. Tính toán lại điểm trung bình của Bác sĩ này
      await _updateDoctorRating(review.doctorId);

      notifyListeners();
    } catch (e) {
      print("❌ Lỗi gửi đánh giá: $e");
    }
  }

  // Hàm phụ: Tính trung bình cộng sao của bác sĩ
  Future<void> _updateDoctorRating(int doctorId) async {
    try {
      // Lấy tất cả review của bác sĩ này
      final snap = await _firestore
          .collection('reviews')
          .where('doctorId', isEqualTo: doctorId)
          .get();

      if (snap.docs.isEmpty) return;

      double totalRating = 0;
      for (var doc in snap.docs) {
        totalRating += doc['rating'];
      }

      double average = totalRating / snap.docs.length;

      // Cập nhật lại trường 'rating' trong bảng doctors
      await _firestore.collection('doctors').doc(doctorId.toString()).update({
        'rating': average,
        'reviewCount': snap.docs.length,
      });

      // Load lại danh sách bác sĩ để UI cập nhật sao mới
      await fetchDoctors();
    } catch (e) {
      print("❌ Lỗi cập nhật sao bác sĩ: $e");
    }
  }

  Future<void> fetchReviewsByDoctor(int doctorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snap = await _firestore
          .collection('reviews')
          .where('doctorId', isEqualTo: doctorId)
          .orderBy('timestamp', descending: true)
          .get();

      _doctorReviews = snap.docs
          .map((doc) => Review.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print("❌ Lỗi lấy review: $e");
      _doctorReviews = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateDoctorFee(int doctorId, double newFee) async {
    try {
      // Cập nhật trên Firestore
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(doctorId.toString())
          .update({'serviceFee': newFee});

      // Cập nhật lại danh sách local trong app
      int index = _doctors.indexWhere((d) => d.id == doctorId);
      if (index != -1) {
        // Giả sử model Doctor có hàm copyWith
        _doctors[index] = Doctor(
          id: _doctors[index].id,
          name: _doctors[index].name,
          specialty: _doctors[index].specialty,
          description: _doctors[index].description,
          serviceFee: newFee.toInt(), // Cập nhật giá mới
          rating: _doctors[index].rating,
          imageUrl: _doctors[index].imageUrl,
        );
        notifyListeners();
      }
    } catch (e) {
      print("Lỗi khi cập nhật giá: $e");
    }
  }
}
