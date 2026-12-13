import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../login_screen.dart';
import 'admin_common.dart';
import 'approve_craftsmen_screen.dart';
import 'manage_users_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    } catch (e) {
      showResult(context, 'Could not sign out: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Admin Dashboard',
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Sign out',
          onPressed: () => _signOut(context),
        ),
      ],
      child: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _tile(context, 'Manage Users', Icons.people_outline,
              const ManageUsersScreen()),
          _tile(context, 'Approve Craftsmen', Icons.verified_user_outlined,
              const ApproveCraftsmenScreen()),
          _tile(context, 'Reports', Icons.bar_chart, const ReportsScreen()),
          _tile(context, 'Settings', Icons.settings_outlined,
              const SettingsScreen()),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String label, IconData icon, Widget page) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: adminColor),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
