class Doctor {
  final int? id;
  final String name;
  final String specialty;
  final String description;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final int serviceFee; // Phí khám bệnh

  Doctor({
    this.id,
    required this.name,
    required this.specialty,
    required this.description,
    this.imageUrl,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.serviceFee = 0,
  });

  // [HÀM QUAN TRỌNG ĐỂ SỬA LỖI CỦA BẠN]
  Doctor copyWith({
    int? id,
    String? name,
    String? specialty,
    String? description,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    int? serviceFee,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      serviceFee: serviceFee ?? this.serviceFee,
    );
  }

  factory Doctor.fromMap(Map<String, dynamic> json) => Doctor(
    id: json['id'],
    name: json['name'] ?? '',
    specialty: json['specialty'] ?? '',
    description: json['description'] ?? '',
    imageUrl: json['imageUrl'],
    rating: (json['rating'] ?? 0.0).toDouble(),
    reviewCount: json['reviewCount'] ?? 0,
    serviceFee: json['serviceFee'] ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'specialty': specialty,
    'description': description,
    'imageUrl': imageUrl,
    'rating': rating,
    'reviewCount': reviewCount,
    'serviceFee': serviceFee,
  };
}
