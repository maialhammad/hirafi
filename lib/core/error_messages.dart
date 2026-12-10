import 'package:firebase_auth/firebase_auth.dart';

String friendlyError(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'البريد أو كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'هذا البريد مسجّل مسبقاً';
      case 'weak-password':
        return 'كلمة المرور ضعيفة (6 أحرف على الأقل)';
      case 'invalid-email':
        return 'صيغة البريد غير صحيحة';
      case 'too-many-requests':
        return 'محاولات كثيرة، جرّبي بعد قليل';
      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت';
    }
  }
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'ما عندك صلاحية لهذا الإجراء';
      case 'unavailable':
        return 'تحقق من اتصال الإنترنت';
    }
  }
  return e.toString().replaceFirst('Exception: ', '');
}
