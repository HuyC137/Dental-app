class User {
  final int? id;
  final String username;
  final String password;
  final String? fullName;
  final String? email;
  final String role;
  // [MỚI] Thêm 2 trường này
  final String? phoneNumber;
  final String? avatarUrl;

  User({
    this.id,
    required this.username,
    required this.password,
    this.fullName,
    this.email,
    this.role = 'Patient',
    this.phoneNumber, // [MỚI]
    this.avatarUrl, // [MỚI]
  });

  factory User.fromMap(Map<String, dynamic> json) => User(
    id: json['id'],
    username: json['username'] ?? '',
    password: json['password'] ?? '',
    fullName: json['fullName'] ?? '',
    email: json['email'],
    role: json['role'] ?? 'Patient',
    // [MỚI] Lấy dữ liệu an toàn
    phoneNumber: json['phoneNumber'],
    avatarUrl: json['avatarUrl'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'password': password,
    'fullName': fullName,
    'email': email,
    'role': role,
    // [MỚI]
    'phoneNumber': phoneNumber,
    'avatarUrl': avatarUrl,
  };
}
