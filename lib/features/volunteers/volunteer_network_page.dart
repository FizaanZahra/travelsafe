import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/volunteer.dart';

/// Purpose: show verified volunteers near the user and let the user
/// offer to help as a volunteer.
class VolunteerNetworkPage extends StatefulWidget {
  const VolunteerNetworkPage({super.key});

  @override
  State<VolunteerNetworkPage> createState() => _VolunteerNetworkPageState();
}

class _VolunteerNetworkPageState extends State<VolunteerNetworkPage> {
  bool _isAvailable = false;
  bool _isLoading = true;
  String? _errorMessage;
  List<NearbyVolunteer> _volunteers = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final available = await backend.getVolunteerAvailability();
      final volunteers = await backend.getNearbyVolunteers();
      if (!mounted) return;
      setState(() {
        _isAvailable = available;
        _volunteers = volunteers;
        _isLoading = false;
        _errorMessage = null;
      });
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    }
  }

  Future<void> _setAvailable(bool value) async {
    setState(() => _isAvailable = value);
    try {
      await backend.setVolunteerAvailability(value);
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _isAvailable = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Volunteers')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.emergency),
                    ),
                  ),
                )
              : ListView(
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
                          _isAvailable
                              ? 'You may get alerts from nearby users.'
                              : 'Turn on to help others near you.',
                        ),
                        value: _isAvailable,
                        onChanged: _setAvailable,
                      ),
                    ),
                    const SizedBox(height: 24),

                    SectionHeader('Verified volunteers near you'),
                    if (_volunteers.isEmpty)
                      const AppCard(
                        child: Text(
                          'No verified volunteers are available right now.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      for (final volunteer in _volunteers) ...[
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.15),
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
                              volunteer.distanceKm == null
                                  ? 'Verified volunteer'
                                  : '${volunteer.distanceKm!.toStringAsFixed(1)} km away',
                            ),
                            trailing: const StatusBadge(
                              label: 'Verified',
                              color: AppColors.success,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                    const SizedBox(height: 8),
                    Text(
                      backend.isDemoMode
                          ? 'Demo mode: sample volunteers are shown.'
                          : 'New volunteers are marked unverified until an '
                              'admin verifies them.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
    );
  }
}
