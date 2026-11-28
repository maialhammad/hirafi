import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'hide Field;
import 'craftsman_details_screen.dart';
import '../core/db_constants.dart';

class CraftsmenSearchScreen extends StatefulWidget {
  final String searchQuery;

  const CraftsmenSearchScreen({
    super.key,
    this.searchQuery = '',
  });

  @override
  State<CraftsmenSearchScreen> createState() =>
      _CraftsmenSearchScreenState();
}

class _CraftsmenSearchScreenState extends State<CraftsmenSearchScreen> {
  late final TextEditingController searchController;

@override
void initState() {
  super.initState();
  searchController = TextEditingController(
    text: widget.searchQuery,
  );
}

  String selectedCity = 'all';
  ///////////////////////////////////////String selectedCategory = 'all';

  final Map<String, String> categories = {
    'plumbing': 'سباكة',
    'electrical': 'كهرباء',
    'carpentry': 'نجارة',
    'painting': 'دهان',
    'ac_repair': 'تكييف وتبريد',
    'cleaning': 'تنظيف',
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ابحث عن حرفي'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                hintText: 'ابحث باسم الحرفي...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              initialValue: selectedCity,
              decoration: const InputDecoration(
                labelText: 'المدينة',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: 'all',
                  child: Text('كل المدن'),
                ),
                ...jordanCities.entries.map(
                  (city) => DropdownMenuItem(
                    value: city.key,
                    child: Text(city.value['ar']!),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() => selectedCity = value ?? 'all');
              },
            ),
          ),
          const SizedBox(height: 12),
          
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(Col.craftsmen)
                  .where(Field.approved, isEqualTo: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('حدث خطأ أثناء تحميل الحرفيين'),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final craftsmen = snapshot.data?.docs ?? [];

                
final filteredCraftsmen = craftsmen.where((doc) {
  final data = doc.data();

  final name = (data[Field.name] ?? '').toString().toLowerCase();
  final city = (data[Field.city] ?? '').toString().toLowerCase();

  final categoryIds =
      List<String>.from(data[Field.categoryIds] ?? []);

  final query = searchController.text.trim().toLowerCase();

  final categoryNames = categoryIds
      .map((id) => categories[id] ?? id)
      .join(' ')
      .toLowerCase();

  final matchesSearch = query.isEmpty ||
      name.contains(query) ||
      city.contains(query) ||
      categoryNames.contains(query) ||
      categoryIds.any((id) => id.toLowerCase().contains(query));

  final matchesCity =
      selectedCity == 'all' || city == selectedCity.toLowerCase();

  

return matchesSearch && matchesCity;}).toList();


                if (filteredCraftsmen.isEmpty) {
                  return const Center(
                    child: Text('ما في حرفيين مطابقين للبحث'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredCraftsmen.length,
                  itemBuilder: (context, index) {
                    final data = filteredCraftsmen[index].data();

                    final name = data[Field.name]?.toString() ?? '';
                    final city = data[Field.city]?.toString() ?? '';
                    final price = data[Field.pricePerHour]?.toString() ?? '0';
                    final rating = data[Field.rating]?.toString() ?? '0';

                    final categoryIds =
                        List<String>.from(data[Field.categoryIds] ?? []);

                    final categoryNames = categoryIds
                        .map((id) => categories[id] ?? id)
                        .join('، ');

                    final cityName =
                        jordanCities[city]?['ar'] ?? city;

                    return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CraftsmanDetailsScreen(
                                  craftsmanId: filteredCraftsmen[index].id,
                                ),
                              ),
                            );
                          },
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            name,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const SizedBox(height: 8),
                              Text('المدينة: $cityName'),
                              Text('السعر: $price دينار / ساعة'),
                              Text('التقييم: ⭐ $rating'),
                              Text('التخصص: $categoryNames'),
                            ],
                            ),
                              leading: const CircleAvatar(
                                child: Icon(Icons.person),
                              ),
                            ),
                          );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}