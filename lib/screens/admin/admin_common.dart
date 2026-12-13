import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/db_constants.dart';

final adminDb = FirebaseFirestore.instance;
const adminColor = Color(0xFFFF6B35);

String value(Map<String, dynamic> data, String key) => '${data[key] ?? '—'}';

class AdminPage extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;

  const AdminPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, auth) {
          if (auth.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = auth.data;
          if (user == null) {
            return const Center(child: Text('Please sign in.'));
          }

          // Watch the account so access is removed if its role or status changes.
          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: adminDb.collection(Col.users).doc(user.uid).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Could not verify your access.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data!.data();
              if (data?[Field.role] != Role.admin ||
                  data?[Field.status] != UserStatus.active) {
                return const Center(child: Text('Admin access is required.'));
              }
              return child;
            },
          );
        },
      ),
    );
  }
}

// Check the admin account again before writing to Firestore.
Future<String> requireAdmin(Transaction tx) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) throw StateError('Sign in required');

  final account = await tx.get(adminDb.collection(Col.users).doc(uid));
  final data = account.data();
  if (data?[Field.role] != Role.admin ||
      data?[Field.status] != UserStatus.active) {
    throw StateError('Admin access required');
  }
  return uid;
}

void logAction(Transaction tx, String uid, String action, String description) {
  tx.set(adminDb.collection(Col.activityLogs).doc(), {
    Field.actorUid: uid,
    Field.action: action,
    Field.description: description,
    Field.createdAt: FieldValue.serverTimestamp(),
  });
}

void showResult(BuildContext context, String message) {
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
