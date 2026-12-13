import 'package:cloud_firestore/cloud_firestore.dart' hide Field;
import 'package:flutter/material.dart';

import '../../core/db_constants.dart';
import 'admin_common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _timeout = TextEditingController();
  final _days = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _settingsRef = adminDb.collection(Col.settings).doc('app');

  bool _maintenance = false;
  bool _busy = false;
  bool _loaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final data = (await _settingsRef.get()).data();
      if (!mounted) return;
      if (data == null) throw StateError('settings/app is missing');

      setState(() {
        _timeout.text = '${data[Field.inactivityTimeoutMinutes] ?? ''}';
        _days.text = '${data[Field.maxAdvanceBookingDays] ?? ''}';
        _maintenance = data[Field.maintenanceMode] == true;
        _loaded = true;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not load settings: $e');
    }
  }

  String? _validate(String? text) {
    final number = int.tryParse(text ?? '') ?? 0;
    return number <= 0 ? 'Enter a whole number greater than zero.' : null;
  }

  Future<void> _saveSettings() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);

    try {
      await adminDb.runTransaction((tx) async {
        await requireAdmin(tx);
        // Update only the settings managed by this screen.
        tx.update(_settingsRef, {
          Field.inactivityTimeoutMinutes: int.parse(_timeout.text),
          Field.maxAdvanceBookingDays: int.parse(_days.text),
          Field.maintenanceMode: _maintenance,
        });
      });
      if (mounted) showResult(context, 'Settings saved.');
    } catch (e) {
      if (mounted) showResult(context, 'Could not save settings: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _timeout.dispose();
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(title: 'Settings', child: _settingsBody());
  }

  Widget _settingsBody() {
    if (_error != null) return Center(child: Text(_error!));
    if (!_loaded) return const Center(child: CircularProgressIndicator());

    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _timeout,
            enabled: !_busy,
            validator: _validate,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Inactivity timeout (minutes)'),
          ),
          TextFormField(
            controller: _days,
            enabled: !_busy,
            validator: _validate,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Maximum advance booking days'),
          ),
          SwitchListTile(
            title: const Text('Maintenance mode'),
            value: _maintenance,
            onChanged: _busy ? null : (enabled) => setState(() => _maintenance = enabled),
          ),
          FilledButton(
            onPressed: _busy ? null : _saveSettings,
            child: const Text('Save settings'),
          ),
        ],
      ),
    );
  }
}
