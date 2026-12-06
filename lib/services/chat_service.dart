
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/db_constants.dart';

class ChatService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // الوصول إلى رسائل حجز محدد
  CollectionReference<Map<String, dynamic>> _messages(
    String bookingId,
  ) {
    return _firestore
        .collection(Col.bookings)
        .doc(bookingId)
        .collection(Col.messages);
  }

  // الاستماع للرسائل بشكل فوري
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(
    String bookingId,
  ) {
    return _messages(bookingId)
        .orderBy('createdAt')
        .snapshots();
  }

  // إرسال رسالة جديدة
  Future<void> sendMessage({
    required String bookingId,
    required String senderUid,
    required String text,
  }) async {
    final message = text.trim();

    if (message.isEmpty || message.length > 1000) {
      throw ArgumentError('Message must be between 1 and 1000 characters.');
    }

    await _messages(bookingId).add({
      'senderUid': senderUid,
      'text': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
