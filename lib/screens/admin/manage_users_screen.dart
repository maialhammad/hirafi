import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:flutter/material.dart';

import '../../core/db_constants.dart';
import 'admin_common.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String _search = '';
  bool _busy = false;

  Future<void> _changeStatus(
    DocumentReference<Map<String, dynamic>> ref,
    String status,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change account status?'),
        content: Text('Set this account’s status to $status?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;

    setState(() => _busy = true);
    try {
      await adminDb.runTransaction((tx) async {
        final uid = await requireAdmin(tx);
        final data = (await tx.get(ref)).data();
        // Admin accounts cannot be changed from this screen.
        if (data == null || ref.id == uid || data[Field.role] == Role.admin) {
          throw StateError('Cannot modify admin accounts');
        }
        tx.update(ref, {
          Field.status: status,
          Field.updatedAt: FieldValue.serverTimestamp(),
        });
        logAction(tx, uid, LogAction.userStatusChanged, '${ref.id}: $status');
      });
      if (mounted) showResult(context, 'Account status updated.');
    } catch (e) {
      if (mounted) showResult(context, 'Could not update the account: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Manage Users',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search by name, email or role',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (text) => setState(() => _search = text.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: adminDb.collection(Col.users).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load users.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = snapshot.data!.docs.where((doc) {
                  return [Field.name, Field.email, Field.role].any(
                    (key) => value(doc.data(), key).toLowerCase().contains(_search),
                  );
                }).toList();
                if (users.isEmpty) {
                  return const Center(child: Text('No users found.'));
                }
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) => _userCard(users[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _userCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final details = [Field.email, Field.phone, Field.city, Field.role, Field.status]
        .map((key) => '$key: ${value(data, key)}')
        .join('\n');

    return Card(
      child: ListTile(
        title: Text(value(data, Field.name)),
        subtitle: Text(details),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          enabled: !_busy && data[Field.role] != Role.admin,
          onSelected: (status) => _changeStatus(doc.reference, status),
          itemBuilder: (_) => [
            UserStatus.active,
            UserStatus.suspended,
            UserStatus.banned,
          ].map((status) => PopupMenuItem(value: status, child: Text(status)))
              .toList(),
        ),
      ),
    );
  }
}
