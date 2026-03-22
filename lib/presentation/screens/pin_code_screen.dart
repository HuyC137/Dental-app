import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'admin_screen.dart';
import 'doctor_screen.dart';

class PinCodeScreen extends StatefulWidget {
  final bool isSetup; // true: Tạo PIN mới, false: Xác thực PIN
  final String?
  userRole; // Nếu có role -> Chuyển trang sau khi xong. Nếu null -> Chỉ đóng dialog.
  final String userId; // Bắt buộc để lưu/đọc đúng người

  const PinCodeScreen({
    super.key,
    this.isSetup = false,
    this.userRole,
    required this.userId,
  });

  @override
  State<PinCodeScreen> createState() => _PinCodeScreenState();
}

class _PinCodeScreenState extends State<PinCodeScreen> {
  String currentPin = "";
  String? storedPin;
  bool isLoading = true;

  // Key lưu trữ: pin_123
  String get _storageKey => 'pin_${widget.userId}';

  @override
  void initState() {
    super.initState();
    _loadStoredPin();
  }

  Future<void> _loadStoredPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      storedPin = prefs.getString(_storageKey);
      isLoading = false;
    });
  }

  Future<void> _savePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, currentPin);
  }

  void _onKeyPress(String value) async {
    if (currentPin.length < 4) {
      setState(() {
        currentPin += value;
      });

      if (currentPin.length == 4) {
        await Future.delayed(const Duration(milliseconds: 200));

        if (widget.isSetup) {
          // --- TRƯỜNG HỢP 1: TẠO PIN MỚI ---
          await _savePin();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("✅ Đã tạo mã PIN thành công!")),
            );

            // [LOGIC MỚI] Kiểm tra xem có cần chuyển trang không
            if (widget.userRole != null) {
              // Nếu có Role (tức là đi từ Login sang) -> Vào thẳng Home
              _navigateToHome();
            } else {
              // Nếu không có Role (tức là đi từ Profile) -> Chỉ cần đóng màn hình lại
              Navigator.pop(context);
            }
          }
        } else {
          // --- TRƯỜNG HỢP 2: XÁC THỰC ĐĂNG NHẬP ---
          if (storedPin == null) {
            // Lỗi logic (đáng lẽ không được vào đây nếu chưa có PIN)
            if (mounted) Navigator.pop(context);
          } else if (currentPin == storedPin) {
            // ĐÚNG PIN -> VÀO HOME
            if (mounted) _navigateToHome();
          } else {
            // SAI PIN
            _showError("Sai mã PIN! Vui lòng thử lại.");
            setState(() {
              currentPin = "";
            });
          }
        }
      }
    }
  }

  void _navigateToHome() {
    if (widget.userRole == 'Admin') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AdminScreen()),
        (route) => false,
      );
    } else if (widget.userRole == 'Doctor') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DoctorScreen()),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _onDelete() {
    if (currentPin.isNotEmpty) {
      setState(
        () => currentPin = currentPin.substring(0, currentPin.length - 1),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      // Nếu đang xác thực đăng nhập hoặc bắt buộc tạo PIN thì ẩn nút Back
      appBar: (widget.isSetup && widget.userRole == null)
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Icon(
              widget.isSetup ? Icons.lock_reset : Icons.shield,
              size: 60,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            Text(
              widget.isSetup ? "Tạo mã PIN mới" : "Xác thực bảo mật",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                widget.isSetup
                    ? "Bạn chưa có mã PIN. Vui lòng tạo 4 số để bảo vệ tài khoản."
                    : "Vui lòng nhập mã PIN xác thực",
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < currentPin.length
                        ? Colors.blue
                        : Colors.grey[300],
                  ),
                ),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  if (index == 9) return const SizedBox();
                  if (index == 11) {
                    return IconButton(
                      onPressed: _onDelete,
                      icon: const Icon(
                        Icons.backspace_outlined,
                        size: 30,
                        color: Colors.red,
                      ),
                    );
                  }
                  String number = (index == 10) ? "0" : "${index + 1}";
                  return InkWell(
                    onTap: () => _onKeyPress(number),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.withOpacity(0.05),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        number,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
