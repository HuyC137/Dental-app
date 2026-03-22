import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../../data/models/doctor_model.dart';
import 'package:intl/intl.dart';

class DoctorReviewsScreen extends StatefulWidget {
  final Doctor doctor;
  const DoctorReviewsScreen({super.key, required this.doctor});

  @override
  State<DoctorReviewsScreen> createState() => _DoctorReviewsScreenState();
}

class _DoctorReviewsScreenState extends State<DoctorReviewsScreen> {
  @override
  void initState() {
    super.initState();
    // Gọi hàm lấy review khi mở màn hình
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.doctor.id != null) {
        context.read<AppointmentProvider>().fetchReviewsByDoctor(
          widget.doctor.id!,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    final reviews = provider.doctorReviews;

    return Scaffold(
      appBar: AppBar(title: Text("Đánh giá: ${widget.doctor.name}")),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : reviews.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_border, size: 60, color: Colors.grey),
                  Text("Bác sĩ này chưa có đánh giá nào."),
                ],
              ),
            )
          : Column(
              children: [
                // Phần tổng quan (Header)
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.amber.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${reviews.length}",
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        "lượt đánh giá",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),

                // Danh sách chi tiết
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      // Parse ngày tháng
                      String dateStr = "";
                      try {
                        dateStr = DateFormat(
                          "dd/MM/yyyy",
                        ).format(DateTime.parse(review.timestamp));
                      } catch (e) {
                        dateStr = "";
                      }

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue[100],
                          child: Text(review.reviewerName[0].toUpperCase()),
                        ),
                        title: Row(
                          children: [
                            Text(
                              review.reviewerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: List.generate(5, (i) {
                                return Icon(
                                  i < review.rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  size: 14,
                                  color: Colors.amber,
                                );
                              }),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Text(
                              review.comment,
                              style: const TextStyle(color: Colors.black87),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
