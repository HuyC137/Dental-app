class Appointment {
  final int? id;
  final String patientName;
  final String date;
  final String service;
  final int status;
  final String? doctorName;
  final String code;
  final int? doctorId;
  final int? userId;
  final String? diagnosis;
  final String? prescription;
  final int fee; // [MỚI] Phí khám lưu trong lịch hẹn

  Appointment({
    this.id,
    required this.patientName,
    required this.date,
    required this.service,
    this.status = 0,
    this.doctorName,
    required this.code,
    this.doctorId,
    this.userId,
    this.diagnosis,
    this.prescription,
    this.fee = 0, // [MỚI]
  });

  factory Appointment.fromMap(Map<String, dynamic> json) => Appointment(
    id: json['id'],
    patientName: json['patientName'] ?? '',
    date: json['date'] ?? '',
    service: json['service'] ?? '',
    status: json['status'] ?? 0,
    doctorName: json['doctorName'],
    code: json['code'] ?? '',
    doctorId: json['doctorId'],
    userId: json['userId'],
    diagnosis: json['diagnosis'],
    prescription: json['prescription'],
    fee: json['fee'] ?? 0, // [MỚI]
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'patientName': patientName,
    'date': date,
    'service': service,
    'status': status,
    'doctorName': doctorName,
    'code': code,
    'doctorId': doctorId,
    'userId': userId,
    'diagnosis': diagnosis,
    'prescription': prescription,
    'fee': fee, // [MỚI]
  };
}
