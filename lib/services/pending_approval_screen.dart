import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/login_screen.dart';

class PendingApprovalScreen extends StatelessWidget {
  final bool rejected;
  const PendingApprovalScreen({super.key, this.rejected = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                rejected ? Icons.cancel_outlined : Icons.hourglass_top,
                size: 80,
                color: rejected ? Colors.red : Colors.orange,
              ),
              const SizedBox(height: 20),
              Text(
                rejected ? 'تم رفض طلبك' : 'طلبك قيد المراجعة',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                rejected
                    ? 'تواصل مع الإدارة لمعرفة السبب.'
                    : 'سنفعّل حسابك فور موافقة الإدارة على بياناتك.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              OutlinedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                },
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
