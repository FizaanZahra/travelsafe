import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';

/// Purpose: quick menu for the three emergency actions.
/// S = SOS, P = Silent Protection, F = Fake Call.
class EmergencyActionsPage extends StatefulWidget {
  const EmergencyActionsPage({super.key});

  @override
  State<EmergencyActionsPage> createState() => _EmergencyActionsPageState();
}

class _EmergencyActionsPageState extends State<EmergencyActionsPage> {
  bool _isStarting = false;

  Future<void> _startEmergency(String type) async {
    if (_isStarting) return;
    setState(() => _isStarting = true);

    try {
      await backend.startEmergency(type: type);
      if (!mounted) return;
      Navigator.pushNamed(context, Routes.sosStatus);
    } on BackendException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Actions'),
        backgroundColor: AppColors.emergency,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Get help quickly',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Choose the action that fits your situation.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),

          _ActionCard(
            letter: 'S',
            title: 'SOS – Full Emergency',
            description:
                'Creates an emergency alert, notifies your guardians and '
                'starts location sharing for the alert.',
            color: AppColors.emergency,
            onTap: _isStarting ? null : () => _startEmergency('sos'),
          ),
          const SizedBox(height: 12),

          _ActionCard(
            letter: 'P',
            title: 'P – Silent Protection',
            description:
                'Discreet emergency activation. No obvious alert on the '
                'screen.',
            color: AppColors.warning,
            onTap: _isStarting
                ? null
                : () => Navigator.pushNamed(context, Routes.silentProtection),
          ),
          const SizedBox(height: 12),

          _ActionCard(
            letter: 'F',
            title: 'F – Fake Call',
            description:
                'Simulate an incoming call to leave an uncomfortable '
                'situation.',
            color: AppColors.secondary,
            onTap: _isStarting
                ? null
                : () => Navigator.pushNamed(context, Routes.fakeCall),
          ),
          if (_isStarting) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 8),
            const Text(
              'Starting emergency alert...',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String letter;
  final String title;
  final String description;
  final Color color;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.letter,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Text(
                  letter,
                  style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
