import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_90/core/db_constants.dart';
import 'package:flutter_application_90/core/error_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('slotId يطابق صيغة القواعد', () {
    expect(slotId('abc', '2026-12-10', 9), 'abc_2026-12-10_9');
  });

  test('ساعات العمل صحيحة', () {
    expect(WorkHours.start < WorkHours.end, isTrue);
    expect(WorkHours.end <= 24, isTrue);
  });

  test('رسالة خطأ الدخول بالعربي', () {
    final e = FirebaseAuthException(code: 'wrong-password');
    expect(friendlyError(e), 'البريد أو كلمة المرور غير صحيحة');
  });
}
