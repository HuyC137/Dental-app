import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AddDoctorScreen extends StatefulWidget {
  const AddDoctorScreen({super.key});

  @override
  State<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _descController = TextEditingController();
  final _feeController = TextEditingController(text: "200000"); // Thêm phí khám mặc định

  bool _isLoading = false;

  // Màu chủ đạo
  final Color _primaryColor = const Color(0xFF1CBFA8);
  final Color _bgColor = const Color(0xFFF5F7FA);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _specialtyController.dispose();
    _descController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  // Hàm xử lý lưu
  Future<void> _handleSave() async {
    // Validate cơ bản
    if (_usernameController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng nhập đầy đủ thông tin bắt buộc (*)."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    // Gọi hàm đăng ký (Lưu ý: Bạn cần đảm bảo hàm registerDoctor trong AuthProvider
    // hỗ trợ tham số serviceFee, nếu chưa thì có thể bỏ qua dòng này hoặc update Provider)
    bool success = await auth.registerDoctor(
      _usernameController.text.trim(),
      _passwordController.text.trim(),
      _nameController.text.trim(),
      _specialtyController.text.trim(),
      _descController.text.trim(),
      serviceFee: int.tryParse(_feeController.text) ?? 0,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Đã thêm bác sĩ thành công!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context); // Quay lại màn hình trước
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ Lỗi: Tài khoản có thể đã tồn tại hoặc mất kết nối."),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text("Thêm Bác Sĩ Mới", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header trang trí
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: const Icon(Icons.person_add_alt_1, size: 60, color: Colors.white70),
          ),
          
          // Form nhập liệu
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle("Thông tin đăng nhập"),
                  const SizedBox(height: 10),
                  _buildCardContainer(
                    children: [
                      _buildTextField(_usernameController, "Tài khoản *", Icons.account_circle),
                      const Divider(height: 1, indent: 50),
                      _buildTextField(_passwordController, "Mật khẩu *", Icons.lock, isPassword: true),
                    ],
                  ),

                  const SizedBox(height: 25),
                  _buildSectionTitle("Thông tin cá nhân & Chuyên môn"),
                  const SizedBox(height: 10),
                  _buildCardContainer(
                    children: [
                      _buildTextField(_nameController, "Họ và Tên *", Icons.badge),
                      const Divider(height: 1, indent: 50),
                      _buildTextField(_specialtyController, "Chuyên khoa", Icons.medical_services),
                      const Divider(height: 1, indent: 50),
                      _buildTextField(_feeController, "Phí khám (VNĐ)", Icons.attach_money, isNumber: true),
                      const Divider(height: 1, indent: 50),
                      _buildTextField(_descController, "Mô tả / Kinh nghiệm", Icons.description, maxLines: 3),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Nút Lưu
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 5,
                        shadowColor: _primaryColor.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24, height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              "LƯU THÔNG TIN",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget tiêu đề section
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  // Widget Container bọc các input (tạo hiệu ứng Card)
  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // Widget TextField tùy chỉnh
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isPassword = false,
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[500]),
        prefixIcon: Icon(icon, color: _primaryColor),
        border: InputBorder.none, // Xóa viền mặc định để dùng viền của Container
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}