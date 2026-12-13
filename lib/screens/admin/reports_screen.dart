import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:flutter/material.dart';

import '../../core/db_constants.dart';
import 'admin_common.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Future<Map<String, int>> _report;

  @override
  void initState() {
    super.initState();
    _report = _loadReport();
  }

  Future<Map<String, int>> _loadReport() async {
    final users = adminDb.collection(Col.users);
    final craftsmen = adminDb.collection(Col.craftsmen);
    final bookings = adminDb.collection(Col.bookings);

    final queries = <String, Query<Map<String, dynamic>>>{
      'Total users': users,
      'Craftsmen accounts': users.where(Field.role, isEqualTo: Role.craftsman),
      'Approved craftsmen': craftsmen.where(Field.approved, isEqualTo: true),
      'Pending approvals': craftsmen.where(
        Field.verificationStatus,
        isEqualTo: VerificationStatus.pending,
      ),
      'Total bookings': bookings,
      'Completed bookings': bookings.where(Field.status, isEqualTo: BookingStatus.completed),
      'Cancelled bookings': bookings.where(Field.status, isEqualTo: BookingStatus.cancelled),
      'Complaints': adminDb.collection(Col.complaints),
    };

    // Only fetch the counts; reports do not need the full documents.
    final entries = await Future.wait(queries.entries.map((entry) async {
      final result = await entry.value.count().get();
      return MapEntry(entry.key, result.count ?? 0);
    }));
    return Map.fromEntries(entries);
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Reports',
      actions: [
        IconButton(
          onPressed: () => setState(() => _report = _loadReport()),
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: FutureBuilder<Map<String, int>>(
        future: _report,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text('Could not load statistics. Tap refresh to try again.'),
            );
          }
          return ListView(
            children: snapshot.data!.entries.map((entry) {
              return Card(
                child: ListTile(
                  title: Text(entry.key),
                  trailing: Text(
                    '${entry.value}',
                    style: const TextStyle(fontSize: 22, color: adminColor),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
