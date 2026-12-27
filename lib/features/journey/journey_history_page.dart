import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/mock/mock_journey.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/journey.dart';

/// Purpose: show past journeys and how each one ended.
class JourneyHistoryPage extends StatelessWidget {
  const JourneyHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journey History')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionHeader('Your journeys (${mockJourneys.length})'),
          for (final journey in mockJourneys) ...[
            _JourneyCard(journey: journey),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          const Text(
            'Demo data: real journey history comes from the journeys API.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  final Journey journey;

  const _JourneyCard({required this.journey});

  @override
  Widget build(BuildContext context) {
    final endedSafely = journey.status == 'Ended safely';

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
                StatusBadge(
                  label: journey.status,
                  color: endedSafely ? AppColors.success : AppColors.warning,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
