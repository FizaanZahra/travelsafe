import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/services.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/journey.dart';

/// Purpose: show past journeys and how each one ended.
class JourneyHistoryPage extends StatefulWidget {
  const JourneyHistoryPage({super.key});

  @override
  State<JourneyHistoryPage> createState() => _JourneyHistoryPageState();
}

class _JourneyHistoryPageState extends State<JourneyHistoryPage> {
  late final Future<List<Journey>> _future;

  @override
  void initState() {
    super.initState();
    _future = backend.getJourneys();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journey History')),
      body: FutureBuilder<List<Journey>>(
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

          final journeys = snapshot.data ?? const <Journey>[];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SectionHeader('Your journeys (${journeys.length})'),
              if (journeys.isEmpty)
                const AppCard(
                  child: Text(
                    'No journeys yet. Start a Safety Timer in Travel Mode.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                for (final journey in journeys) ...[
                  _JourneyCard(journey: journey),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 8),
              Text(
                backend.isDemoMode
                    ? 'Demo mode: sample journeys are shown.'
                    : 'Journeys are saved in your account.',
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

class _JourneyCard extends StatelessWidget {
  final Journey journey;

  const _JourneyCard({required this.journey});

  @override
  Widget build(BuildContext context) {
    final color = switch (journey.status) {
      'ended_safely' => AppColors.success,
      'alert_raised' => AppColors.emergency,
      'cancelled' => AppColors.textSecondary,
      _ => AppColors.primary,
    };

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE3F2FD),
            child: Icon(Icons.route, color: AppColors.secondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${journey.from} → ${journey.to}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${Formatters.date(journey.startedAt)}, '
                  '${Formatters.time(journey.startedAt)} • '
                  '${Formatters.duration(journey.duration)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                StatusBadge(label: journey.statusLabel, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
