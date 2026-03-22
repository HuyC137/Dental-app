import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import 'pin_code_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isLogin = true;

  // Màu chủ đạo cho Nha khoa (Xanh ngọc/Mint)
  final Color _primaryColor = const Color(0xFF1CBFA8);
  final Color _accentColor = const Color(0xFF0E8C7F);

  @override
  Widget build(BuildContext context) {
    // Lấy kích thước màn hình
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        height: size.height,
        width: double.infinity,
        child: Stack(
          children: [
            // 1. Phần nền Gradient phía trên
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: size.height * 0.45,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_primaryColor, _accentColor],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo giả lập
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: Icon(
                        Icons.medical_services_rounded, // Icon nha khoa hơn
                        size: 50,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "DENTAL CARE",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Text(
                      "Chăm sóc nụ cười của bạn",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 40), // Đẩy nội dung lên trên
                  ],
                ),
              ),
            ),

            // 2. Phần Form đăng nhập (Card nổi)
            Positioned(
              top: size.height * 0.35,
              left: 20,
              right: 20,
              bottom: 20,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 15,
                            spreadRadius: 5,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tiêu đề form
                          Center(
                            child: Text(
                              _isLogin ? 'Đăng Nhập' : 'Tạo Tài Khoản',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Username
                          _buildTextField(
                            controller: _usernameController,
                            label: 'Tài khoản',
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 16),

                          // Email (Chỉ hiện khi đăng ký)
                          if (!_isLogin) ...[
                            _buildTextField(
                              controller: _emailController,
                              label: 'Email',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Password
                          _buildTextField(
                            controller: _passwordController,
                            label: 'Mật khẩu',
                            icon: Icons.lock_outline,
                            obscureText: true,
                          ),
                          const SizedBox(height: 16),

                          // Confirm Password (Chỉ hiện khi đăng ký)
                          if (!_isLogin) ...[
                            _buildTextField(
                              controller: _confirmPasswordController,
                              label: 'Nhập lại mật khẩu',
                              icon: Icons.lock_reset_outlined,
                              obscureText: true,
                            ),
                            const SizedBox(height: 16),
                          ],

                          const SizedBox(height: 10),

                          // Button Hành động
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _handleAuthAction,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: Text(
                                _isLogin ? 'ĐĂNG NHẬP' : 'ĐĂNG KÝ NGAY',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Chuyển đổi trạng thái Login/Register
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isLogin = !_isLogin;
                          _usernameController.clear();
                          _passwordController.clear();
                          _emailController.clear();
                          _confirmPasswordController.clear();
                        });
                      },
                      child: RichText(
                        text: TextSpan(
                          text: _isLogin
                              ? 'Chưa có tài khoản? '
                              : 'Đã có tài khoản? ',
                          style: TextStyle(color: Colors.grey[600]),
                          children: [
                            TextSpan(
                              text: _isLogin ? 'Đăng ký' : 'Đăng nhập',
                              style: TextStyle(
                                color: _primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget TextField dùng chung để code gọn và đẹp hơn
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
        prefixIcon: Icon(icon, color: _primaryColor),
        filled: true,
        fillColor: Colors.grey[50], // Màu nền nhẹ cho input
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: _primaryColor, width: 2),
        ),
      ),
    );
  }

  void _handleAuthAction() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final email = _emailController.text.trim();
    final authProvider = context.read<AuthProvider>();

    if (username.isEmpty || password.isEmpty) {
      _showSnackBar('Vui lòng nhập tài khoản và mật khẩu', isError: true);
      return;
    }

    if (!_isLogin) {
      if (email.isEmpty) {
        _showSnackBar('Vui lòng nhập Email', isError: true);
        return;
      }
      if (password != confirmPassword) {
        _showSnackBar('Mật khẩu nhập lại không khớp!', isError: true);
        return;
      }
    }

    if (_isLogin) {
      // --- XỬ LÝ ĐĂNG NHẬP ---
      bool success = await authProvider.login(username, password);

      if (success) {
        if (!mounted) return;
        final user = authProvider.currentUser;

        if (user != null && user.id != null) {
          final prefs = await SharedPreferences.getInstance();

          // Lấy PIN theo ID riêng của User
          final storedPin = prefs.getString('pin_${user.id}');

          if (storedPin != null && storedPin.isNotEmpty) {
            // TRƯỜNG HỢP 1: ĐÃ CÓ PIN
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PinCodeScreen(
                  isSetup: false,
                  userRole: user.role,
                  userId: user.id.toString(),
                ),
              ),
            );
          } else {
            // TRƯỜNG HỢP 2: CHƯA CÓ PIN
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PinCodeScreen(
                  isSetup: true,
                  userRole: user.role,
                  userId: user.id.toString(),
                ),
              ),
            );
          }
        }
      } else if (mounted) {
        _showSnackBar('Sai tài khoản hoặc mật khẩu', isError: true);
      }
    } else {
      // --- XỬ LÝ ĐĂNG KÝ ---
      bool success = await authProvider.register(
        username,
        password,
        "New User",
        email,
      );
      if (success && mounted) {
        _showSnackBar('Đăng ký thành công! Vui lòng đăng nhập.');
        setState(() {
          _isLogin = true;
          _emailController.clear();
          _passwordController.clear();
          _confirmPasswordController.clear();
        });
      } else if (mounted) {
        _showSnackBar('Tài khoản đã tồn tại hoặc lỗi kết nối', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }
}