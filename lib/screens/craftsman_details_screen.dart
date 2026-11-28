
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Field;

import '../core/db_constants.dart';

class CraftsmanDetailsScreen extends StatelessWidget {
  final String craftsmanId;

  const CraftsmanDetailsScreen({
    super.key,
    required this.craftsmanId,
  });

  static const Color orange = Color(0xFFFF6B35);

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
      appBar: AppBar(
        title: const Text('ملف الحرفي'),
        backgroundColor: orange,
        foregroundColor: Colors.white,
      ),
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
            return const Center(
              child: Text('الحرفي غير موجود'),
            );
          }

          final data = snapshot.data!.data()!;

          if (data[Field.approved] != true) {
            return const Center(
              child: Text('هذا الملف غير متاح حاليًا'),
            );
          }

          final name = data[Field.name]?.toString() ?? 'حرفي';
          final city = data[Field.city]?.toString() ?? '';
          final price = data[Field.pricePerHour]?.toString() ?? '0';
          final rating = data[Field.rating]?.toString() ?? '0';

          final categoryIds =
              List<String>.from(data[Field.categoryIds] ?? []);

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
                  backgroundColor: Color(0xFFFFE5D9),
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: orange,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                _infoCard(
                  Icons.location_on,
                  'المدينة',
                  cityName,
                ),
                _infoCard(
                  Icons.home_repair_service,
                  'التخصصات',
                  categoryNames,
                ),
                _infoCard(
                  Icons.payments,
                  'السعر لكل ساعة',
                  '$price دينار',
                ),
                _infoCard(
                  Icons.star,
                  'التقييم',
                  '⭐ $rating',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: orange),
        title: Text(
          title,
          textAlign: TextAlign.right,
        ),
        subtitle: Text(
          value.isEmpty ? 'غير محدد' : value,
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}
