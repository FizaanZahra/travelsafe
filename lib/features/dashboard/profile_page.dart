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
import '../../models/guardian.dart';
import '../../models/user.dart';

/// Purpose: show basic user information and trusted guardians.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfileData {
  final AppUser? user;
  final List<Guardian> guardians;

  const _ProfileData({required this.user, required this.guardians});
}

class _ProfilePageState extends State<ProfilePage> {
  late final Future<_ProfileData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_ProfileData> _load() async {
    final user = await backend.getCurrentUser();
    final guardians = await backend.getGuardians();
    return _ProfileData(user: user, guardians: guardians);
  }

  Future<void> _logout() async {
    try {
      await backend.logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.login,
        (route) => false,
      );
    } on BackendException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<_ProfileData>(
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

          final data = snapshot.data!;
          final user = data.user;
          final name = user?.fullName ?? 'TravelSafe user';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 10),
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  child: Text(
                    Formatters.initials(name),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              const SectionHeader('Your details'),
              AppCard(
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: user?.email ?? '-',
                    ),
                    const Divider(height: 24),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: (user?.phone ?? '').isEmpty ? '-' : user!.phone,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              SectionHeader('Trusted guardians (${data.guardians.length})'),
              AppCard(
                child: data.guardians.isEmpty
                    ? const Text(
                        'No guardians yet. Add them from Guardian Setup after '
                        'registration.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < data.guardians.length; i++) ...[
                            if (i > 0) const Divider(height: 24),
                            _InfoRow(
                              icon: Icons.person_outline,
                              label: data.guardians[i].relation,
                              value: data.guardians[i].name,
                            ),
                          ],
                        ],
                      ),
              ),

              const SizedBox(height: 24),
              AppButton(
                label: 'Log out',
                icon: Icons.logout,
                filled: false,
                onPressed: _logout,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.secondary, size: 22),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
