import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_90/core/app_strings.dart';

import '../core/db_constants.dart';
import '../core/error_messages.dart';
import '../services/notification_service.dart';
//import '../services/pending_approval_screen.dart';
import 'craftsman_profile_setup_screen.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;

  Future<void> forgotPassword(BuildContext context) async {
    final c = TextEditingController(text: emailController.text.trim());
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة كلمة المرور'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
    if (email == null || email.isEmpty) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (_) {}
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('إذا كان البريد مسجلاً، وصلك رابط الاستعادة'),
      ),
    );
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final notificationService = NotificationService();
      await notificationService.initialize();

      final installationId = notificationService.installationId;

      if (installationId != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(credential.user!.uid)
            .set({
              'fcmInstallationIds': FieldValue.arrayUnion([installationId]),
            }, SetOptions(merge: true));
      }

      final firebaseUser = credential.user;

      // التحقق من تفعيل البريد الإلكتروني
      // if (!firebaseUser.emailVerified) {
      //   await FirebaseAuth.instance.signOut();
      //   throw Exception('فعّل بريدك من الرابط اللي وصلك أولاً');
      // }

      if (firebaseUser == null) {
        throw Exception('Unable to identify user');
      }

      final db = FirebaseFirestore.instance;

      final userDoc = await db
          .collection(Col.users)
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();
        throw Exception('User profile not found');
      }

      final userData = userDoc.data()!;
      final role = userData[Field.role];
      final fullName = userData[Field.name] ?? 'User';
      final status = userData[Field.status];

      if (status != UserStatus.active) {
        await FirebaseAuth.instance.signOut();
        throw Exception('Your account is not active');
      }

      if (role != Role.customer &&
          role != Role.craftsman &&
          role != Role.admin) {
        await FirebaseAuth.instance.signOut();
        throw Exception('Invalid user role');
      }

      final effectiveRole = role;

      if (role == Role.craftsman) {
        final craftsmanDoc = await db
            .collection(Col.craftsmen)
            .doc(firebaseUser.uid)
            .get();

        if (!mounted) return;

        // Craftsman has not completed professional profile
        if (!craftsmanDoc.exists) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const CraftsmanProfileSetupScreen(),
            ),
          );
          return;
        }

        final craftsmanData = craftsmanDoc.data()!;

        final isApproved =
            craftsmanData[Field.approved] == true &&
            craftsmanData[Field.verificationStatus] ==
                VerificationStatus.approved;
        // Pending or rejected craftsman uses customer interface
        // Pending or rejected craftsman uses customer interface
        if (!isApproved) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  HomeScreen(role: Role.customer, fullName: fullName),
            ),
          );
          return;
        }
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              HomeScreen(role: effectiveRole, fullName: fullName),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.handyman, size: 75),
                const SizedBox(height: 16),
                Text(
                  context.tr('welcome_to_hirafi'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                const SizedBox(height: 35),

                Text(context.tr('email')),

                SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 20),

                Text(context.tr('password')),
                const SizedBox(height: 8),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                TextButton(
                  onPressed: () => forgotPassword(context),
                  child: Text('نسيت كلمة المرور؟'),
                ),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : login,

                    child: isLoading
                        ? const CircularProgressIndicator()
                        : Text(context.tr('Login')),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(context.tr('dont_have_account')),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },
                      child: Text(context.tr('signup')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              appLocale.value = appLocale.value.languageCode == 'ar'
                  ? const Locale('en')
                  : const Locale('ar');
            },
          ),
        ],
      ),
    );
  }
}
