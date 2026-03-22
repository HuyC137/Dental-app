class Review {
  final String id;
  final int doctorId;
  final int userId;
  final int appointmentId; // Để đảm bảo 1 lịch chỉ đánh giá 1 lần
  final double rating; // 1.0 đến 5.0
  final String comment;
  final String timestamp;
  final String reviewerName; // Tên người đánh giá

  Review({
    required this.id,
    required this.doctorId,
    required this.userId,
    required this.appointmentId,
    required this.rating,
    required this.comment,
    required this.timestamp,
    required this.reviewerName,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'doctorId': doctorId,
    'userId': userId,
    'appointmentId': appointmentId,
    'rating': rating,
    'comment': comment,
    'timestamp': timestamp,
    'reviewerName': reviewerName,
  };

  factory Review.fromMap(Map<String, dynamic> map) => Review(
    id: map['id'],
    doctorId: map['doctorId'],
    userId: map['userId'],
    appointmentId: map['appointmentId'],
    rating: map['rating'].toDouble(),
    comment: map['comment'],
    timestamp: map['timestamp'],
    reviewerName: map['reviewerName'],
  );
}
