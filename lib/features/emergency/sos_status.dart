import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/emergency_alert.dart';

/// Purpose: show the status of the latest SOS or Silent Protection alert.
class SOSStatusPage extends StatefulWidget {
  const SOSStatusPage({super.key});

  @override
  State<SOSStatusPage> createState() => _SOSStatusPageState();
}

class _SOSStatusPageState extends State<SOSStatusPage> {
  late Future<EmergencyAlert?> _future;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _future = backend.getLatestEmergency();
  }

  Future<void> _cancelEmergency(EmergencyAlert alert) async {
    if (_isClosing) return;
    setState(() => _isClosing = true);

    try {
      await backend.closeEmergency(alert.id, cancelled: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emergency cancelled. Location sharing stopped.')),
      );
      Navigator.pop(context);
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _isClosing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS Status'),
        backgroundColor: AppColors.emergency,
      ),
      body: FutureBuilder<EmergencyAlert?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.emergency),
                ),
              ),
            );
          }

          final alert = snapshot.data;
          if (alert == null || !alert.isActive) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 72,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No active emergency',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You are not in an active SOS or Silent Protection alert.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Return',
                    icon: Icons.arrow_back,
                    filled: false,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(Icons.sos, size: 72, color: AppColors.emergency),
              const SizedBox(height: 12),
              Text(
                alert.isSos ? 'SOS Activated' : 'Silent Protection Active',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.emergency,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                alert.isSos
                    ? 'Emergency protection has been activated.'
                    : 'Discreet emergency protection has been activated.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 20),

              _StatusItem(
                icon: Icons.people,
                title: 'Guardians',
                status: alert.guardiansNotified > 0
                    ? '${alert.guardiansNotified} guardian(s) notified'
                    : 'No guardians added yet',
                done: alert.guardiansNotified > 0,
              ),
              const _StatusItem(
                icon: Icons.local_police,
                title: 'Police / Control Room',
                status: 'Not connected in this version',
                done: false,
              ),
              _StatusItem(
                icon: Icons.location_on,
                title: 'Live Location',
                status: alert.trackingSessionId != null
                    ? 'Sharing started'
                    : 'Not started',
                done: alert.trackingSessionId != null,
              ),
              _StatusItem(
                icon: Icons.groups,
                title: 'Nearby Volunteers',
                status: alert.volunteersFound > 0
                    ? '${alert.volunteersFound} verified volunteer(s) available'
                    : 'Volunteer alert is not automatic yet',
                done: alert.volunteersFound > 0,
              ),
              _StatusItem(
                icon: Icons.videocam,
                title: 'Evidence Recording',
                status: alert.isSos
                    ? 'Use Evidence Vault to save a recording'
                    : 'Off',
                done: false,
              ),

              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Alerts are saved in your account. Real SMS, push '
                        'and police messages are not sent in this version.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppButton(
                label: _isClosing
                    ? 'Cancelling...'
                    : 'I Am Safe – Cancel Emergency',
                icon: Icons.check_circle_outline,
                filled: false,
                foregroundColor: AppColors.success,
                onPressed: _isClosing ? null : () => _cancelEmergency(alert),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Return'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String status;
  final bool done;

  const _StatusItem({
    required this.icon,
    required this.title,
    required this.status,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: done ? AppColors.success : AppColors.warning,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          status,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: StatusBadge(
          label: done ? 'Active' : 'Pending',
          color: done ? AppColors.success : AppColors.warning,
        ),
      ),
    );
  }
}
