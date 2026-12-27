import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/mock/mock_user.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/section_header.dart';

/// Purpose: main hub. The user reaches every safety feature from here.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final firstName = mockUser.fullName.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TravelSafe'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(context, Routes.profile),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Hello, $firstName',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'How can TravelSafe help you today?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),

          // Emergency SOS card
          Card(
            color: AppColors.emergency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              onTap: () => Navigator.pushNamed(context, Routes.emergencyActions),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Row(
                  children: [
                    Icon(Icons.sos, color: Colors.white, size: 42),
                    SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency SOS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'SOS, Silent Protection (P), Fake Call (F)',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
          const SectionHeader('Travel & journey'),
          FeatureTile(
            icon: Icons.directions_walk,
            title: 'Travel Mode',
            subtitle: 'Plan a journey with a safety timer',
            color: AppColors.primary,
            onTap: () => Navigator.pushNamed(context, Routes.travelMode),
          ),
          const SizedBox(height: 10),
          FeatureTile(
            icon: Icons.verified_user_outlined,
            title: 'Reach Safe',
            subtitle: 'Tell your guardians you reached safely',
            color: AppColors.success,
            onTap: () => Navigator.pushNamed(context, Routes.reachSafe),
          ),
          const SizedBox(height: 10),
          FeatureTile(
            icon: Icons.history,
            title: 'Journey History',
            subtitle: 'See your past journeys',
            color: AppColors.secondary,
            onTap: () => Navigator.pushNamed(context, Routes.journeyHistory),
          ),

          const SizedBox(height: 24),
          const SectionHeader('Safety tools'),
          FeatureTile(
            icon: Icons.location_on_outlined,
            title: 'Live Tracking',
            subtitle: 'Share your live location with guardians',
            color: AppColors.emergency,
            onTap: () => Navigator.pushNamed(context, Routes.liveTracking),
          ),
          const SizedBox(height: 10),
          FeatureTile(
            icon: Icons.folder_special_outlined,
            title: 'Evidence Vault',
            subtitle: 'Your private emergency evidence',
            color: AppColors.secondary,
            onTap: () => Navigator.pushNamed(context, Routes.evidenceVault),
          ),

          const SizedBox(height: 24),
          const SectionHeader('Community'),
          FeatureTile(
            icon: Icons.groups_outlined,
            title: 'Nearby Volunteers',
            subtitle: 'Find verified helpers near you',
            color: AppColors.primary,
            onTap: () => Navigator.pushNamed(context, Routes.volunteers),
          ),

          const SizedBox(height: 24),
          const Text(
            'Demo mode: screens show sample data until the backend is '
            'connected.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
