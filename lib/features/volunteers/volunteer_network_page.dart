import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/mock/mock_volunteers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';

/// Purpose: show verified volunteers near the user and let the user
/// offer to help as a volunteer.
class VolunteerNetworkPage extends StatefulWidget {
  const VolunteerNetworkPage({super.key});

  @override
  State<VolunteerNetworkPage> createState() => _VolunteerNetworkPageState();
}

class _VolunteerNetworkPageState extends State<VolunteerNetworkPage> {
  bool _isAvailableAsVolunteer = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Volunteers')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text(
                'Available as a volunteer',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _isAvailableAsVolunteer
                    ? 'You may get alerts from nearby users.'
                    : 'Turn on to help others near you.',
              ),
              value: _isAvailableAsVolunteer,
              onChanged: (value) =>
                  setState(() => _isAvailableAsVolunteer = value),
            ),
          ),
          const SizedBox(height: 24),

          SectionHeader('Verified volunteers near you'),
          for (final volunteer in mockVolunteers) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  child: Text(
                    Formatters.initials(volunteer.name),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                title: Text(volunteer.name),
                subtitle: Text(
                  '${volunteer.distanceKm.toStringAsFixed(1)} km away',
                ),
                trailing: StatusBadge(
                  label: 'Verified',
                  color: AppColors.success,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 8),
          const Text(
            'Demo data: volunteers must be verified by the backend before '
            'they receive alerts. Nearby search needs the location API.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
