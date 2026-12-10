import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/db_constants.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String fullName;
  final String role;

  const ProfileScreen({super.key, required this.fullName, required this.role});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with WidgetsBindingObserver {
  String? currentPhone;
  bool isSavingPhone = false;
  late String currentName;
  bool isSaving = false;
  bool isSavingEmail = false;

  @override
  void initState() {
    super.initState();
    currentName = widget.fullName;

    if (widget.role == Role.craftsman) {
      _loadPhone();
    }
  }

  Future<void> _loadPhone() async {
    if (widget.role != Role.craftsman) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection(Col.craftsmen)
          .doc(user.uid)
          .get();

      if (!mounted) return;

      setState(() {
        currentPhone = doc.data()?[Field.phone] as String?;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تعذر تحميل رقم الهاتف: $e')));
    }
  }

  String get roleTitle {
    switch (widget.role) {
      case Role.customer:
        return 'عميل';
      case Role.craftsman:
        return 'حرفي';
      case Role.admin:
        return 'مدير النظام';
      default:
        return 'مستخدم';
    }
  }

  Future<void> editName() async {
    final controller = TextEditingController(text: currentName);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل الاسم'),
        content: TextField(
          controller: controller,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(labelText: 'الاسم الكامل'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty || newName == currentName) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection(Col.users)
          .doc(user.uid)
          .update({
            Field.name: newName,
            Field.updatedAt: FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      setState(() {
        currentName = newName;
        isSaving = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم تحديث الاسم بنجاح')));
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحديث الاسم: $e')));
    }
  }

  Future<void> editEmail() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد مستخدم مسجل الدخول')),
      );
      return;
    }

    if (user.email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('البريد الإلكتروني غير متوفر')),
      );
      return;
    }
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,

        title: const Text('تغيير البريد الإلكتروني'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني الجديد',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور الحالية',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    if (!mounted) return;

    final newEmail = emailController.text.trim();
    final password = passwordController.text;

    if (result != true) return;

    if (newEmail.isEmpty ||
        !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(newEmail)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل بريداً إلكترونياً صحيحاً')),
      );
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('أدخل كلمة المرور الحالية')));
      return;
    }

    if (newEmail == user.email) return;

    setState(() => isSavingEmail = true);

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);

      await user.verifyBeforeUpdateEmail(newEmail);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'أرسلنا رابط التحقق إلى بريدك الجديد. افتح الرابط لإتمام التغيير.',
          ),
          duration: Duration(seconds: 5),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          message = 'كلمة المرور غير صحيحة';
          break;
        case 'email-already-in-use':
          message = 'هذا البريد مستخدم مسبقاً';
          break;
        case 'invalid-email':
          message = 'البريد الإلكتروني غير صحيح';
          break;
        case 'requires-recent-login':
          message = 'سجّلي الدخول مرة أخرى ثم حاولي تغيير البريد';
          break;
        default:
          message = 'تعذر تغيير البريد الإلكتروني: ${e.message ?? e.code}';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    } finally {
      if (mounted) {
        setState(() => isSavingEmail = false);
      }
    }
  }

  Future<void> editPhone() async {
    final controller = TextEditingController(text: currentPhone ?? '');
    if (widget.role != Role.craftsman) return;

    final entered = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('تعديل رقم الهاتف'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            labelText: 'رقم الهاتف',
            //hintText: '0791234567 أو +962791234567',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    //controller.dispose();

    if (entered == null) return;

    final newPhone = entered.replaceAll(RegExp(r'[\s-]'), '');

    if (newPhone.length < 9 ||
        newPhone.length > 15 ||
        !RegExp(r'^\+?[0-9]+$').hasMatch(newPhone)) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('أدخل رقم هاتف صحيح')));
      return;
    }

    if (newPhone == currentPhone) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => isSavingPhone = true);

    try {
      final db = FirebaseFirestore.instance;
      final userRef = db.collection(Col.users).doc(user.uid);

      final batch = db.batch();

      batch.update(userRef, {
        Field.phone: newPhone,
        Field.updatedAt: FieldValue.serverTimestamp(),
      });

      // إذا كان المستخدم حرفياً، حدّث رقمه في ملف الحرفي أيضاً.
      if (widget.role == Role.craftsman) {
        final craftsmanRef = db.collection(Col.craftsmen).doc(user.uid);

        batch.update(craftsmanRef, {
          Field.phone: newPhone,
          Field.updatedAt: FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      if (!mounted) return;

      setState(() => currentPhone = newPhone);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم تحديث رقم الهاتف')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل تحديث رقم الهاتف: $e')));
    } finally {
      if (mounted) {
        setState(() => isSavingPhone = false);
      }
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget profileItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Color.from(alpha: 1, red: 0.02, green: 0.392, blue: 0.475),
            size: 30,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [const SizedBox(height: 5), Text(value)],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('my_account')), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 25),

            const CircleAvatar(radius: 48, child: Icon(Icons.person, size: 55)),

            const SizedBox(height: 15),

            Text(currentName),

            Text(roleTitle),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(context.tr('full_name')),
                    subtitle: Text(currentName),
                    trailing: const Icon(Icons.edit, size: 18),
                    onTap: editName,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: Text(context.tr('email')),
                    subtitle: Text(user?.email ?? ''),
                    trailing: isSavingEmail
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.edit, size: 18),
                    onTap: isSavingEmail ? null : editEmail,
                  ),
                  if (widget.role == Role.craftsman)
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: const Text('رقم الهاتف'),
                      subtitle: Text(
                        currentPhone?.isNotEmpty == true
                            ? currentPhone!
                            : 'لم يتم إضافة رقم هاتف',
                      ),
                      trailing: isSavingPhone
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.edit, size: 18),
                      onTap: isSavingPhone ? null : editPhone,
                    ),

                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(context.tr('language')),
                    onTap: () {
                      appLocale.value = appLocale.value.languageCode == 'ar'
                          ? const Locale('en')
                          : const Locale('ar');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            profileItem(
              icon: Icons.person_outline,
              title: 'الاسم الكامل',
              value: currentName,
            ),

            profileItem(
              icon: Icons.email_outlined,
              title: 'البريد الإلكتروني',
              value: user?.email ?? 'غير متوفر',
            ),

            if (widget.role == Role.craftsman) ...[
              profileItem(
                icon: Icons.phone_outlined,
                title: 'رقم الهاتف',
                value: currentPhone ?? 'غير متوفر',
              ),
              if (widget.role == Role.craftsman) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: isSavingPhone ? null : editPhone,
                    icon: const Icon(Icons.phone_outlined),
                    label: Text(
                      isSavingPhone ? 'جاري الحفظ...' : 'تعديل رقم الهاتف',
                    ),
                    style: OutlinedButton.styleFrom(side: const BorderSide()),
                  ),
                ),
              ],
            ],

            profileItem(
              icon: Icons.badge_outlined,
              title: 'نوع الحساب',
              value: roleTitle,
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isSaving ? null : editName,
                icon: const Icon(Icons.edit),
                label: Text(isSaving ? 'جاري الحفظ...' : 'تعديل الاسم'),
                style: ElevatedButton.styleFrom(),
              ),
            ),

            const SizedBox(height: 12),
            const SizedBox(height: 12),

            /*SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: editEmail,
                  icon: const Icon(Icons.email_outlined),
                  label: const Text('تغيير البريد الإلكتروني'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(

                    ),
                  ),
                ),
              ),*/
            const SizedBox(height: 12),

            /*SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: refreshEmail,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('تحديث البريد بعد التحقق'),
              ),
            ),*/
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text('تسجيل الخروج'),
                style: OutlinedButton.styleFrom(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
