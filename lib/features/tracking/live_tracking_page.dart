import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/guardian.dart';

/// Purpose: show who can see the user's location and switch sharing on/off.
/// The sharing switch is saved in the user's account.
/// Demo location only: real GPS and the map come in the next phase.
class LiveTrackingPage extends StatefulWidget {
  const LiveTrackingPage({super.key});

  @override
  State<LiveTrackingPage> createState() => _LiveTrackingPageState();
}

class _LiveTrackingPageState extends State<LiveTrackingPage> {
  bool _isSharing = true;
  bool _isLoading = true;
  String? _errorMessage;
  List<Guardian> _guardians = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sharing = await backend.getLocationSharing();
      final guardians = await backend.getGuardians();
      if (!mounted) return;
      setState(() {
        _isSharing = sharing;
        _guardians = guardians;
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

  Future<void> _setSharing(bool value) async {
    setState(() => _isSharing = value);
    try {
      await backend.setLocationSharing(value);
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _isSharing = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking')),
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
                            color: _isSharing
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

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
                          Icon(
                            Icons.map_outlined,
                            size: 56,
                            color: AppColors.secondary,
                          ),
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
                            'Real GPS and map come in the next phase.',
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
                        onChanged: _setSharing,
                      ),
                    ),
                    const SizedBox(height: 24),

                    SectionHeader('Guardians viewing (${_guardians.length})'),
                    if (_guardians.isEmpty)
                      const AppCard(
                        child: Text(
                          'No guardians yet. Add guardians from Guardian Setup '
                          'to share your location.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      for (final guardian in _guardians) ...[
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFE3F2FD),
                              child: Icon(
                                Icons.person,
                                color: AppColors.secondary,
                              ),
                            ),
                            title: Text(guardian.name),
                            subtitle: Text(guardian.relation),
                            trailing: StatusBadge(
                              label: _isSharing ? 'Can view' : 'Paused',
                              color: _isSharing
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                    const SizedBox(height: 8),
                    const Text(
                      'Demo location: the phone location is not read yet. '
                      'The sharing switch is saved to your account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
    );
  }
}
