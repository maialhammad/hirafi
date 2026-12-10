import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/db_constants.dart';
import 'craftsman_profile_setup_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final Map<String, Future<Widget>> _cache = {};

  Future<Widget> _getDestination(User user) {
    return _cache.putIfAbsent(user.uid, () => _resolveUser(user));
  }

  Future<Widget> _resolveUser(User user) async {
    final db = FirebaseFirestore.instance;

    final userDoc = await db.collection(Col.users).doc(user.uid).get();

    if (!userDoc.exists) {
      await FirebaseAuth.instance.signOut();
      return const LoginScreen();
    }

    final data = userDoc.data()!;
    final role = data[Field.role];
    final fullName = data[Field.name] ?? 'User';
    final status = data[Field.status];

    if (status != UserStatus.active) {
      await FirebaseAuth.instance.signOut();
      return const LoginScreen();
    }

    if (role != Role.customer && role != Role.craftsman && role != Role.admin) {
      await FirebaseAuth.instance.signOut();
      return const LoginScreen();
    }

    if (role == Role.craftsman) {
      final craftsmanDoc = await db
          .collection(Col.craftsmen)
          .doc(user.uid)
          .get();

      if (!craftsmanDoc.exists) {
        return const CraftsmanProfileSetupScreen();
      }

      final craftsmanData = craftsmanDoc.data()!;

      final isApproved =
          craftsmanData[Field.approved] == true &&
          craftsmanData[Field.verificationStatus] ==
              VerificationStatus.approved;

      if (!isApproved) {
        return HomeScreen(role: Role.customer, fullName: fullName);
      }
    }

    return HomeScreen(role: role, fullName: fullName);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return FutureBuilder<Widget>(
          key: ValueKey(user.uid),
          future: _getDestination(user),
          builder: (context, destinationSnapshot) {
            if (destinationSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (destinationSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('تعذر تحميل بيانات الحساب'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _cache.remove(user.uid);
                          });
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return destinationSnapshot.data!;
          },
        );
      },
    );
  }
}
