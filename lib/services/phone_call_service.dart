import 'package:url_launcher/url_launcher.dart';

class PhoneCallService {
  static Future<void> callPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.trim());

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      throw Exception('تعذر فتح تطبيق الاتصال');
    }
  }
}