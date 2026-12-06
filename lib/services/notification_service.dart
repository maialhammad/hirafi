
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  String? _installationId;

  String? get installationId => _installationId;

  Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );


 _messaging.onRegistered.listen((installationId) {
      _installationId = installationId;
    });

    await _messaging.register();
  }
    
  }

