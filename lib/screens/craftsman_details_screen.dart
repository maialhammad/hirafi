import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/db_constants.dart';

String normalizePhone(String raw) {
  return raw.trim().replaceAll(RegExp(r'[\s-]'), '');
}

bool isValidPhone(String phone) {
  return phone.length >= 9 &&
      phone.length <= 15 &&
      RegExp(r'^\+?[0-9]+$').hasMatch(phone);
}

Future<void> callCraftsman(BuildContext context, String? rawPhone) async {
  final phone = normalizePhone(rawPhone ?? '');

  if (!isValidPhone(phone)) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('رقم الهاتف غير متوفر')));
    return;
  }

  final uri = Uri.parse('tel:$phone');

  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('تعذر فتح الاتصال: $e')));
  }
}

class CraftsmanDetailsScreen extends StatelessWidget {
  final String craftsmanId;

  const CraftsmanDetailsScreen({super.key, required this.craftsmanId});

  static const Color orange = Color.fromARGB(255, 10, 92, 114);

  final Map<String, String> categories = const {
    'plumbing': 'سباكة',
    'electrical': 'كهرباء',
    'carpentry': 'نجارة',
    'painting': 'دهان',
    'ac_repair': 'تكييف وتبريد',
    'cleaning': 'تنظيف',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ملف الحرفي')),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection(Col.craftsmen)
            .doc(craftsmanId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('حدث خطأ أثناء تحميل الملف الشخصي'),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('الحرفي غير موجود'));
          }

          final data = snapshot.data!.data()!;

          if (data[Field.approved] != true) {
            return const Center(child: Text('هذا الملف غير متاح حاليًا'));
          }

          final name = data[Field.name]?.toString() ?? 'حرفي';
          final city = data[Field.city]?.toString() ?? '';
          final price = data[Field.pricePerHour]?.toString() ?? '0';
          final ratingCount = (data[Field.ratingCount] as num?)?.toInt() ?? 0;
          final phone = data[Field.phone]?.toString() ?? '';
          final canCall = isValidPhone(normalizePhone(phone));
          final categoryIds = List<String>.from(data[Field.categoryIds] ?? []);

          final categoryNames = categoryIds
              .map((id) => categories[id] ?? id)
              .join('، ');

          final cityName = jordanCities[city]?['ar'] ?? city;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color.fromARGB(255, 7, 79, 96),
                  child: Icon(Icons.person, size: 55),
                ),
                const SizedBox(height: 16),
                Text(name),
                const SizedBox(height: 24),
                _infoCard(Icons.location_on, 'المدينة', cityName),
                _infoCard(Icons.home_repair_service, 'التخصصات', categoryNames),
                _infoCard(Icons.payments, 'السعر لكل ساعة', '$price دينار'),
                _infoCard(
                  Icons.star,
                  'التقييم',
                  ratingCount == 0
                      ? 'لا توجد تقييمات بعد'
                      : '${data[Field.rating] ?? 0} / 5 ($ratingCount تقييم)',
                ),
                _infoCard(Icons.phone, 'رقم الهاتف', phone),
                const SizedBox(height: 20),

                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'آراء العملاء',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 12),

                _reviewsSection(),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: canCall
                        ? () => callCraftsman(context, phone)
                        : null,
                    icon: const Icon(Icons.phone),
                    label: const Text('اتصال بالحرفي'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _reviewsSection() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(Col.reviews)
          .where(Field.craftsmanUid, isEqualTo: craftsmanId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Text('حدث خطأ أثناء تحميل التقييمات');
        }

        final reviews = snapshot.data?.docs.toList() ?? [];

        reviews.sort((a, b) {
          final dateA = a.data()[Field.createdAt] as Timestamp?;
          final dateB = b.data()[Field.createdAt] as Timestamp?;

          return (dateB?.millisecondsSinceEpoch ?? 0).compareTo(
            dateA?.millisecondsSinceEpoch ?? 0,
          );
        });

        if (reviews.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('لا توجد تقييمات حتى الآن'),
            ),
          );
        }

        return Column(
          children: reviews.map((review) {
            final data = review.data();
            final name = data[Field.customerName]?.toString() ?? 'عميل';
            final rating = (data[Field.rating] as num?)?.toInt() ?? 0;
            final comment = data[Field.comment]?.toString() ?? '';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: const Color.fromARGB(255, 11, 108, 125),
                          size: 18,
                        ),
                      ),
                    ),
                    if (comment.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(comment),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color.fromARGB(255, 6, 113, 114)),
        title: Text(title, textAlign: TextAlign.right),
        subtitle: Text(
          value.isEmpty ? 'غير محدد' : value,
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}
