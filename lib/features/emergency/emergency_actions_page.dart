import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

/// Purpose: quick menu for the three emergency actions.
/// S = SOS, P = Silent Protection, F = Fake Call.
class EmergencyActionsPage extends StatelessWidget {
  const EmergencyActionsPage({super.key});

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
                'Alerts your guardians, the control room and nearby '
                'volunteers. Shares live location and starts evidence '
                'recording.',
            color: AppColors.emergency,
            onTap: () => Navigator.pushNamed(context, Routes.sosStatus),
          ),
          const SizedBox(height: 12),

          _ActionCard(
            letter: 'P',
            title: 'P – Silent Protection',
            description:
                'Discreet emergency activation. No obvious alert on the '
                'screen.',
            color: AppColors.warning,
            onTap: () => Navigator.pushNamed(context, Routes.silentProtection),
          ),
          const SizedBox(height: 12),

          _ActionCard(
            letter: 'F',
            title: 'F – Fake Call',
            description:
                'Simulate an incoming call to leave an uncomfortable '
                'situation.',
            color: AppColors.secondary,
            onTap: () => Navigator.pushNamed(context, Routes.fakeCall),
          ),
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
  final VoidCallback onTap;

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
