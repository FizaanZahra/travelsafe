import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/journey.dart';

/// Purpose: let the user confirm that they reached their destination.
/// That marks the active journey safe and stops location sharing.
class ReachSafePage extends StatefulWidget {
  const ReachSafePage({super.key});

  @override
  State<ReachSafePage> createState() => _ReachSafePageState();
}

class _ReachSafePageState extends State<ReachSafePage> {
  late Future<Journey?> _future;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _future = backend.getActiveJourney();
  }

  Future<void> _confirmReached(Journey journey) async {
    if (_isSaving) return;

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

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await backend.reachSafe(journey.id);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Guardians notified: you reached safely.'),
        ),
      );
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reach Safe')),
      body: FutureBuilder<Journey?>(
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

          final journey = snapshot.data;
          if (journey == null) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.route_outlined,
                    size: 72,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No active journey',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Start a Safety Timer in Travel Mode. Then come back here '
                    'when you reach safely.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Open Travel Mode',
                    icon: Icons.directions_walk,
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, Routes.travelMode),
                  ),
                ],
              ),
            );
          }

          return ListView(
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
                        StatusBadge(
                          label: journey.statusLabel,
                          color: AppColors.primary,
                        ),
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
                label: _isSaving ? 'Saving...' : 'I Have Reached Safely',
                icon: Icons.verified_user,
                backgroundColor: AppColors.success,
                onPressed: _isSaving ? null : () => _confirmReached(journey),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'I Feel Unsafe – Emergency Actions',
                icon: Icons.sos,
                filled: false,
                foregroundColor: AppColors.emergency,
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  Routes.emergencyActions,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                backend.isDemoMode
                    ? 'Demo mode: this is sample data.'
                    : 'Reaching safely saves the journey status and a '
                        'notification in your account.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
