import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/mock/mock_journey.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_badge.dart';

/// Purpose: let the user confirm that they reached their destination.
/// That stops the safety timer and tells the guardians.
class ReachSafePage extends StatelessWidget {
  const ReachSafePage({super.key});

  Future<void> _confirmReached(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reached safely?'),
          content: const Text(
            'Your guardians will be told that you reached safely. '
            'Your safety timer will stop.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Yes, I am safe'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Guardians notified: you reached safely (demo).'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journey = mockActiveJourney;

    return Scaffold(
      appBar: AppBar(title: const Text('Reach Safe')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Active journey',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    StatusBadge(label: journey.status, color: AppColors.primary),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${journey.from} → ${journey.to}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Started at ${Formatters.time(journey.startedAt)}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'When you reach your destination, tap the button below. '
            'TravelSafe tells your guardians that you are safe and stops '
            'the safety timer.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'I Have Reached Safely',
            icon: Icons.verified_user,
            backgroundColor: AppColors.success,
            onPressed: () => _confirmReached(context),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'I Feel Unsafe – Emergency Actions',
            icon: Icons.sos,
            filled: false,
            foregroundColor: AppColors.emergency,
            onPressed: () =>
                Navigator.pushReplacementNamed(context, Routes.emergencyActions),
          ),
          const SizedBox(height: 16),
          const Text(
            'Demo mode: guardian notification is simulated until the '
            'backend is connected.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
