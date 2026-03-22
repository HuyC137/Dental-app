import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/user_model.dart';
import 'dart:io';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoggedIn = false;
  List<User> _users = [];

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  List<User> get users => _users;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- HÀM TIỆN ÍCH BĂM MẬT KHẨU ---
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // --- HÀM TIỆN ÍCH CHUYỂN ẢNH SANG BASE64 ---
  Future<String?> _encodeImageToBase64(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      // Firestore giới hạn 1 document 1MB. Base64 làm tăng size ~33%.
      // Giới hạn file ảnh gốc khoảng 700KB để an toàn.
      if (bytes.lengthInBytes > 716800) {
        print("❌ Ảnh quá lớn! Vui lòng chọn ảnh nhỏ hơn 700KB.");
        return null;
      }
      return base64Encode(bytes);
    } catch (e) {
      print("❌ Lỗi encode Base64: $e");
      return null;
    }
  }

  // --- 1. ĐĂNG KÝ USER THƯỜNG ---
  Future<bool> register(
    String username,
    String password,
    String fullName,
    String? email,
  ) async {
    try {
      final checkUser = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .get();

      if (checkUser.docs.isNotEmpty) return false;

      int newId = DateTime.now().millisecondsSinceEpoch;
      String hashedPassword = _hashPassword(password);

      await _firestore.collection('users').doc(newId.toString()).set({
        'id': newId,
        'username': username,
        'password': hashedPassword,
        'fullName': fullName,
        'email': email,
        'role': 'Patient',
        'avatarUrl': '',
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // --- 2. ĐĂNG NHẬP ---
  Future<bool> login(String username, String password) async {
    try {
      String hashedPassword = _hashPassword(password);
      final querySnapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: hashedPassword)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final userData = querySnapshot.docs.first.data();
        _currentUser = User.fromMap(userData);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // --- 3. ĐĂNG XUẤT ---
  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    _users = [];
    notifyListeners();
  }

  // --- 4. LẤY DANH SÁCH USER (ADMIN) ---
  Future<void> fetchAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      _users = snapshot.docs.map((doc) => User.fromMap(doc.data())).toList();
      notifyListeners();
    } catch (e) {
      print("❌ Lỗi fetchUsers: $e");
    }
  }

  // --- 5. CẬP NHẬT THÔNG TIN CÁ NHÂN (PROFILE) ---
  Future<bool> updateProfile({
    required int userId,
    String? fullName,
    String? phoneNumber,
    String? email,
    File? newAvatarFile,
  }) async {
    try {
      String? base64Image;

      // Nếu có ảnh mới -> Chuyển sang Base64
      if (newAvatarFile != null) {
        base64Image = await _encodeImageToBase64(newAvatarFile);
        if (base64Image == null) return false;
      }

      Map<String, dynamic> dataToUpdate = {};
      if (fullName != null) dataToUpdate['fullName'] = fullName;
      if (phoneNumber != null) dataToUpdate['phoneNumber'] = phoneNumber;
      if (email != null) dataToUpdate['email'] = email;
      if (base64Image != null) dataToUpdate['avatarUrl'] = base64Image;

      final userQuery = await _firestore
          .collection('users')
          .where('id', isEqualTo: userId)
          .get();

      if (userQuery.docs.isNotEmpty) {
        await userQuery.docs.first.reference.update(dataToUpdate);

        // Đồng bộ sang collection doctors nếu user là Bác sĩ
        if (_currentUser?.role == 'Doctor') {
          final doctorRef = _firestore
              .collection('doctors')
              .doc(userId.toString());
          Map<String, dynamic> doctorUpdate = {};
          if (fullName != null) doctorUpdate['name'] = fullName;
          if (base64Image != null) doctorUpdate['imageUrl'] = base64Image;

          final docSnap = await doctorRef.get();
          if (docSnap.exists) {
            await doctorRef.update(doctorUpdate);
          }
        }
      }

      // Cập nhật local state
      if (_currentUser != null) {
        _currentUser = User(
          id: _currentUser!.id,
          username: _currentUser!.username,
          password: _currentUser!.password,
          role: _currentUser!.role,
          fullName: fullName ?? _currentUser!.fullName,
          phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
          email: email ?? _currentUser!.email,
          avatarUrl: base64Image ?? _currentUser!.avatarUrl,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      print("❌ Lỗi updateProfile: $e");
      return false;
    }
  }

  // --- 6. ĐỔI MẬT KHẨU ---
  Future<bool> changePassword(
    int userId,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      String hashedOld = _hashPassword(oldPassword);
      String hashedNew = _hashPassword(newPassword);

      final query = await _firestore
          .collection('users')
          .where('id', isEqualTo: userId)
          .where('password', isEqualTo: hashedOld)
          .get();

      if (query.docs.isEmpty) return false;

      await query.docs.first.reference.update({'password': hashedNew});

      if (_currentUser != null && _currentUser!.id == userId) {
        _currentUser = User(
          id: _currentUser!.id,
          username: _currentUser!.username,
          password: hashedNew,
          fullName: _currentUser!.fullName,
          role: _currentUser!.role,
          email: _currentUser!.email,
          phoneNumber: _currentUser!.phoneNumber,
          avatarUrl: _currentUser!.avatarUrl,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // --- 7. ĐĂNG KÝ BÁC SĨ (DÀNH CHO ADMIN) ---
  Future<bool> registerDoctor(
    String username,
    String password,
    String name,
    String specialty,
    String description, {
    int serviceFee = 0,
  }) async {
    try {
      final checkUser = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .get();
      if (checkUser.docs.isNotEmpty) return false;

      int newId = DateTime.now().millisecondsSinceEpoch;
      String hashedPassword = _hashPassword(password);

      await _firestore.collection('users').doc(newId.toString()).set({
        'id': newId,
        'username': username,
        'password': hashedPassword,
        'fullName': name,
        'role': 'Doctor',
      });

      await _firestore.collection('doctors').doc(newId.toString()).set({
        'id': newId,
        'name': name,
        'specialty': specialty,
        'description': description,
        'serviceFee': serviceFee,
        'rating': 5.0,
        'reviewCount': 0,
        'imageUrl': '',
      });

      await fetchAllUsers();
      return true;
    } catch (e) {
      return false;
    }
  }

  // --- 8. XÓA NGƯỜI DÙNG ---
  Future<bool> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      await _firestore.collection('doctors').doc(userId).delete();
      _users.removeWhere((u) => u.id.toString() == userId);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
