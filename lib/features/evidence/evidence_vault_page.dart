import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/evidence_item.dart';

/// Purpose: list saved emergency evidence in one private place.
class EvidenceVaultPage extends StatefulWidget {
  const EvidenceVaultPage({super.key});

  @override
  State<EvidenceVaultPage> createState() => _EvidenceVaultPageState();
}

class _EvidenceVaultPageState extends State<EvidenceVaultPage> {
  late Future<List<EvidenceItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = backend.getEvidence();
  }

  void _reload() {
    setState(() => _future = backend.getEvidence());
  }

  Future<void> _delete(EvidenceItem item) async {
    try {
      await backend.deleteEvidence(item.id);
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evidence deleted.')),
      );
    } on BackendException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'audio':
        return Icons.mic_none;
      case 'video':
        return Icons.videocam_outlined;
      case 'location_log':
        return Icons.place_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evidence Vault')),
      body: FutureBuilder<List<EvidenceItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data ?? const <EvidenceItem>[];
          final error = snapshot.error;

          return ListView(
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
                onPressed: () async {
                  await Navigator.pushNamed(context, Routes.emergencyRecording);
                  if (mounted) _reload();
                },
              ),
              const SizedBox(height: 24),

              if (error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    '$error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.emergency),
                  ),
                )
              else ...[
                SectionHeader('Saved evidence (${items.length})'),
                if (items.isEmpty)
                  const AppCard(
                    child: Text(
                      'No evidence saved yet. Use Emergency Recording to add '
                      'an item.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  for (final item in items) ...[
                    _EvidenceCard(
                      item: item,
                      icon: _iconForType(item.type),
                      onDelete: () => _delete(item),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],

              const SizedBox(height: 8),
              Text(
                backend.isDemoMode
                    ? 'Demo mode: items are kept in memory only.'
                    : 'This stores evidence details in your account. Audio '
                        'and video capture is not added yet.',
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

class _EvidenceCard extends StatelessWidget {
  final EvidenceItem item;
  final IconData icon;
  final VoidCallback onDelete;

  const _EvidenceCard({
    required this.item,
    required this.icon,
    required this.onDelete,
  });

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
                  '${item.typeLabel} • ${Formatters.date(item.recordedAt)} • '
                  '${Formatters.duration(item.duration)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                StatusBadge(label: item.statusLabel, color: AppColors.success),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
