import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import 'pin_code_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  File? _pickedImage;
  bool _isUploading = false;

  // Màu chủ đạo (Đồng bộ với Home/Login)
  final Color _primaryColor = const Color(0xFF1CBFA8);
  final Color _accentColor = const Color(0xFF0E8C7F);
  final Color _bgColor = const Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameController.text = user.fullName ?? '';
      _phoneController.text = user.phoneNumber ?? '';
      _emailController.text = user.email ?? '';
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isUploading = true);
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    if (user != null) {
      bool success = await authProvider.updateProfile(
        userId: user.id!,
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        newAvatarFile: _pickedImage,
      );

      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? '✅ Cập nhật thành công!' : '❌ Lỗi cập nhật!',
            ),
            backgroundColor: success ? Colors.green : Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Styled Dialog
  void _showChangePasswordDialog(BuildContext context) {
    final oldPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.lock_reset, color: _primaryColor),
            const SizedBox(width: 10),
            const Text(
              "Đổi mật khẩu",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogInput(oldPassController, "Mật khẩu cũ"),
            const SizedBox(height: 10),
            _buildDialogInput(newPassController, "Mật khẩu mới"),
            const SizedBox(height: 10),
            _buildDialogInput(confirmPassController, "Nhập lại mật khẩu mới"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              if (newPassController.text != confirmPassController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Mật khẩu mới không khớp!"),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              if (newPassController.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Mật khẩu phải từ 6 ký tự!"),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              final user = context.read<AuthProvider>().currentUser;
              if (user != null && user.id != null) {
                bool success = await context
                    .read<AuthProvider>()
                    .changePassword(
                      user.id!,
                      oldPassController.text,
                      newPassController.text,
                    );
                if (mounted) {
                  if (success) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("✅ Đổi mật khẩu thành công!"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("❌ Mật khẩu cũ không đúng!"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text(
              "Lưu thay đổi",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogInput(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
    final user = context.watch<AuthProvider>().currentUser;
    // Tính toán chiều cao an toàn
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER & AVATAR STACK ---
            // --- HEADER & AVATAR STACK ---
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // 1. Background Header + Khoảng trống đệm (Wrapper)
                // Chúng ta gộp Header và khoảng trống vào một Column để Stack tính toán chiều cao bao trùm tất cả
                Column(
                  children: [
                    Container(
                      height: 220,
                      width: double.infinity,
                      padding: EdgeInsets.only(top: topPadding),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_primaryColor, _accentColor],
                        ),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Custom AppBar inside Header
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                const Expanded(
                                  child: Text(
                                    "Hồ sơ cá nhân",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 48),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),

                Positioned(
                  bottom: 0,
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _pickedImage != null
                              ? FileImage(
                                  _pickedImage!,
                                ) // Hiển thị ảnh vừa chọn từ máy (nếu có)
                              : (user?.avatarUrl != null &&
                                    user!.avatarUrl!.isNotEmpty)
                              ? MemoryImage(base64Decode(user.avatarUrl!))
                                    as ImageProvider // Giải mã chuỗi Base64
                              : null,
                          child:
                              (_pickedImage == null &&
                                  (user?.avatarUrl == null ||
                                      user!.avatarUrl!.isEmpty))
                              ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.grey[400],
                                )
                              : null,
                        ),
                      ),
                      // Camera Icon Button
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage, // Giờ nút này sẽ bấm được
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // LƯU Ý: XÓA widget SizedBox(height: 60) cũ ở đây đi
            // Vì chúng ta đã đưa khoảng trống vào bên trong Stack rồi.
            const SizedBox(
              height: 10,
            ), // Chỉ giữ lại một chút khoảng cách nhỏ nếu cầnq

            const SizedBox(height: 60), // Khoảng trống cho Avatar
            // --- MAIN CONTENT ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vai trò (Badge Style)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "Vai trò: ${user?.role ?? 'User'}",
                        style: TextStyle(
                          color: _primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // GROUP 1: THÔNG TIN CÁ NHÂN
                  const Text(
                    "THÔNG TIN CHUNG",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _buildSectionContainer(
                    children: [
                      _buildTextField(
                        _nameController,
                        "Họ và tên",
                        Icons.person_outline,
                      ),
                      const Divider(height: 1, indent: 50),
                      _buildTextField(
                        _phoneController,
                        "Số điện thoại",
                        Icons.phone_android_outlined,
                        inputType: TextInputType.phone,
                      ),
                      const Divider(height: 1, indent: 50),
                      _buildTextField(
                        _emailController,
                        "Email",
                        Icons.email_outlined,
                        inputType: TextInputType.emailAddress,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // GROUP 2: BẢO MẬT
                  const Text(
                    "BẢO MẬT & CÀI ĐẶT",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _buildSectionContainer(
                    children: [
                      _buildActionTile(
                        icon: Icons.lock_outline,
                        color: Colors.blue,
                        title: "Cài đặt mã PIN",
                        subtitle: "Bảo vệ ứng dụng",
                        onTap: () {
                          if (user != null && user.id != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PinCodeScreen(
                                  isSetup: true,
                                  userId: user.id.toString(),
                                  userRole: user
                                      .role, // Truyền role để PinScreen biết đường về
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1, indent: 50),
                      _buildActionTile(
                        icon: Icons.vpn_key_outlined,
                        color: Colors.orange,
                        title: "Đổi mật khẩu",
                        subtitle: "Thay đổi mật khẩu đăng nhập",
                        onTap: () => _showChangePasswordDialog(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // NÚT LƯU
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: _primaryColor.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isUploading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "LƯU THAY ĐỔI",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget: Container chứa các nhóm input
  Widget _buildSectionContainer({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // Helper Widget: TextField đẹp
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType inputType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          icon: Icon(icon, color: _primaryColor),
          border: InputBorder.none, // Bỏ border mặc định để trông sạch sẽ hơn
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
        ),
      ),
    );
  }

  // Helper Widget: Action Tile cho phần bảo mật
  Widget _buildActionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}
