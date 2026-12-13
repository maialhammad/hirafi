import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:flutter/material.dart';

import '../../core/db_constants.dart';
import 'admin_common.dart';

class ApproveCraftsmenScreen extends StatefulWidget {
  const ApproveCraftsmenScreen({super.key});

  @override
  State<ApproveCraftsmenScreen> createState() => _ApproveCraftsmenScreenState();
}

class _ApproveCraftsmenScreenState extends State<ApproveCraftsmenScreen> {
  bool _busy = false;

  Future<void> _review(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    if (_busy) return;
    setState(() => _busy = true);

    try {
      final verificationRef = adminDb.collection(Col.verifications).doc(doc.id);
      final verification = (await verificationRef.get()).data();
      final user = (await adminDb.collection(Col.users).doc(doc.id).get()).data() ?? {};
      if (!mounted) return;

      final reason = TextEditingController();
      final nationalId = verification?[Field.nationalId];
      final validId = RegExp(r'^\d{10}$').hasMatch('${nationalId ?? ''}');
      final decision = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(value(doc.data(), Field.name)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text([Field.email, Field.phone, Field.city]
                    .map((key) => '$key: ${value(user, key)}')
                    .join('\n')),
                Text([
                  Field.categoryIds,
                  Field.services,
                  Field.experienceYears,
                  Field.pricePerHour,
                  Field.bio,
                ].map((key) => '$key: ${value(doc.data(), key)}').join('\n')),
                Text('National ID: ${nationalId ?? 'Not submitted'}'),
                const Text('Check the applicant’s details before making a decision.'),
                TextField(
                  controller: reason,
                  decoration: const InputDecoration(labelText: 'Rejection reason'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (reason.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, false);
                }
              },
              child: const Text('Reject'),
            ),
            FilledButton(
              onPressed: validId ? () => Navigator.pop(dialogContext, true) : null,
              child: const Text('Approve'),
            ),
          ],
        ),
      );
      final rejection = reason.text.trim();
      reason.dispose();
      if (decision == null || !mounted) return;

      // Re-read the request and ID in case another admin reviewed them first.
      await adminDb.runTransaction((tx) async {
        final uid = await requireAdmin(tx);
        final current = (await tx.get(doc.reference)).data();
        final proof = (await tx.get(verificationRef)).data();

        if (current?[Field.verificationStatus] != VerificationStatus.pending) {
          throw StateError('Request already processed');
        }
        if (decision && (proof?[Field.nationalId] != nationalId || !validId)) {
          throw StateError('Verification changed');
        }

        tx.update(doc.reference, {
          Field.approved: decision,
          Field.verificationStatus: decision
              ? VerificationStatus.approved
              : VerificationStatus.rejected,
          Field.rejectionReason: decision ? FieldValue.delete() : rejection,
          Field.approvedAt: decision
              ? FieldValue.serverTimestamp()
              : FieldValue.delete(),
          Field.updatedAt: FieldValue.serverTimestamp(),
        });

        // Keep the decision, notification and activity log in one transaction.
        tx.set(adminDb.collection(Col.notifications).doc(), {
          Field.fromUid: uid,
          Field.toUid: doc.id,
          Field.read: false,
          Field.type: decision
              ? NotifType.verificationApproved
              : NotifType.verificationRejected,
          Field.text: decision
              ? 'Your application was approved.'
              : 'Application rejected: $rejection',
          Field.createdAt: FieldValue.serverTimestamp(),
        });
        logAction(
          tx,
          uid,
          decision ? LogAction.craftsmanApproved : LogAction.craftsmanRejected,
          doc.id,
        );
      });
      if (mounted) showResult(context, 'Decision saved.');
    } catch (e) {
      if (mounted) showResult(context, 'Could not save the review: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Approve Craftsmen',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: adminDb.collection(Col.craftsmen)
            .where(Field.verificationStatus, isEqualTo: VerificationStatus.pending)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load requests.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data!.docs;
          if (requests.isEmpty) {
            return const Center(child: Text('No pending requests.'));
          }

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return ListTile(
                title: Text(value(request.data(), Field.name)),
                subtitle: Text(value(request.data(), Field.city)),
                trailing: TextButton(
                  onPressed: _busy ? null : () => _review(request),
                  child: const Text('Review'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
