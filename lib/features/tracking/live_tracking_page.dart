import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/mock/mock_guardians.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';

/// Purpose: show the user's current location and who can see it.
/// Uses sample data. Real location needs device permission and the
/// location service (Phase 7).
class LiveTrackingPage extends StatefulWidget {
  const LiveTrackingPage({super.key});

  @override
  State<LiveTrackingPage> createState() => _LiveTrackingPageState();
}

class _LiveTrackingPageState extends State<LiveTrackingPage> {
  bool _isSharing = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 36,
                  color: AppColors.emergency,
                ),
                const SizedBox(width: AppSpacing.md),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current location',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'MG Road, Pune',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: _isSharing ? 'Sharing' : 'Paused',
                  color: _isSharing ? AppColors.success : AppColors.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Map placeholder. The real map comes with the map service.
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              gradient: const LinearGradient(
                colors: [Color(0xFFBBDEFB), Color(0xFFE3F2FD)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, size: 56, color: AppColors.secondary),
                SizedBox(height: 8),
                Text(
                  'Map preview',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'The real map comes in Phase 7.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text(
                'Share live location',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _isSharing
                    ? 'Your guardians can see this location.'
                    : 'Location sharing is paused.',
              ),
              value: _isSharing,
              onChanged: (value) => setState(() => _isSharing = value),
            ),
          ),
          const SizedBox(height: 24),

          SectionHeader('Guardians viewing (${mockGuardians.length})'),
          for (final guardian in mockGuardians) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.person, color: AppColors.secondary),
                ),
                title: Text(guardian.name),
                subtitle: Text(guardian.relation),
                trailing: StatusBadge(
                  label: _isSharing ? 'Notified' : 'Paused',
                  color: _isSharing ? AppColors.success : AppColors.warning,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 8),
          const Text(
            'Demo data: real location sharing needs device permission and '
            'the tracking API.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
