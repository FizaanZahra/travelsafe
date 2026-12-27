import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/mock/mock_evidence.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/evidence_item.dart';

/// Purpose: list saved emergency evidence in one private place.
class EvidenceVaultPage extends StatelessWidget {
  const EvidenceVaultPage({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'Audio':
        return Icons.mic_none;
      case 'Video':
        return Icons.videocam_outlined;
      case 'Location log':
        return Icons.place_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evidence Vault')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  color: AppColors.success,
                  size: 28,
                ),
                const SizedBox(width: AppSpacing.md),
                const Expanded(
                  child: Text(
                    'Your evidence is private. Only you can open it.',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Emergency Recording',
            icon: Icons.fiber_manual_record,
            backgroundColor: AppColors.emergency,
            onPressed: () =>
                Navigator.pushNamed(context, Routes.emergencyRecording),
          ),
          const SizedBox(height: 24),

          SectionHeader('Saved evidence (${mockEvidence.length})'),
          for (final item in mockEvidence) ...[
            _EvidenceCard(
              item: item,
              icon: _iconForType(item.type),
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 8),
          const Text(
            'Demo data: secure storage and encryption come with the backend.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _EvidenceCard extends StatelessWidget {
  final EvidenceItem item;
  final IconData icon;

  const _EvidenceCard({required this.item, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
            child: Icon(icon, color: AppColors.secondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.type} • ${Formatters.date(item.recordedAt)} • '
                  '${Formatters.duration(item.duration)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                StatusBadge(label: item.status, color: AppColors.success),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
