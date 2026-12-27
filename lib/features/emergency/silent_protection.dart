import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';

/// Purpose: discreet emergency activation (Silent Protection).
/// Switching it on saves a "silent" emergency alert in the account.
class SilentProtectionPage extends StatefulWidget {
  const SilentProtectionPage({super.key});

  @override
  State<SilentProtectionPage> createState() => _SilentProtectionPageState();
}

class _SilentProtectionPageState extends State<SilentProtectionPage> {
  bool protectionEnabled = false;
  bool _isBusy = false;
  String? _emergencyId;

  Future<void> _toggleProtection(bool value) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);

    try {
      if (value) {
        final alert = await backend.startEmergency(type: 'silent');
        _emergencyId = alert.id;
        if (!mounted) return;
        setState(() {
          protectionEnabled = true;
          _isBusy = false;
        });
        _showMessage('Silent Protection activated.');
      } else {
        final id = _emergencyId;
        if (id != null) {
          await backend.closeEmergency(id, cancelled: true);
        }
        _emergencyId = null;
        if (!mounted) return;
        setState(() {
          protectionEnabled = false;
          _isBusy = false;
        });
        _showMessage('Silent Protection deactivated.');
      }
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showMessage(error.message);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Silent Protection'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          Icon(
            Icons.volume_off,
            size: 80,
            color: protectionEnabled ? AppColors.success : AppColors.primary,
          ),
          const SizedBox(height: 20),
          const Text(
            'Silent Protection',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Activate protection discreetly without drawing attention to '
            'the emergency.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 30),
          Card(
            color: AppColors.surface,
            child: SwitchListTile(
              activeThumbColor: AppColors.primary,
              title: const Text(
                'Silent Protection',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                _isBusy
                    ? 'Please wait...'
                    : protectionEnabled
                        ? 'Protection is active'
                        : 'Protection is inactive',
              ),
              value: protectionEnabled,
              onChanged: _isBusy ? null : _toggleProtection,
            ),
          ),
          const SizedBox(height: 20),
          if (protectionEnabled)
            const Card(
              color: AppColors.surface,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.security, color: AppColors.success),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text('Silent emergency protection is active.'),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          const Text(
            'Guardians and live location need internet. Real SMS and push '
            'alerts are not set up yet.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
