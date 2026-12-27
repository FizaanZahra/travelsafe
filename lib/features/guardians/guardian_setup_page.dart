import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/guardian.dart';

/// Purpose: choose the people who get alerts when the user needs help.
/// Guardians are saved in Firestore and belong to the logged-in user.
class GuardianSetupPage extends StatefulWidget {
  const GuardianSetupPage({super.key});

  @override
  State<GuardianSetupPage> createState() => _GuardianSetupPageState();
}

class _GuardianSetupPageState extends State<GuardianSetupPage> {
  List<Guardian> _guardians = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadGuardians();
  }

  Future<void> _loadGuardians() async {
    try {
      final list = await backend.getGuardians();
      if (!mounted) return;
      setState(() {
        _guardians = list;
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _addGuardian() async {
    final newGuardian = await showDialog<Guardian>(
      context: context,
      builder: (_) => const _AddGuardianDialog(),
    );

    if (newGuardian == null || !mounted) return;

    try {
      await backend.addGuardian(
        name: newGuardian.name,
        relation: newGuardian.relation,
        phone: newGuardian.phone,
      );
      await _loadGuardians();
      if (!mounted) return;
      _showMessage('${newGuardian.name} added as guardian.');
    } on BackendException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    }
  }

  Future<void> _removeGuardian(Guardian guardian) async {
    try {
      await backend.removeGuardian(guardian.id);
      await _loadGuardians();
    } on BackendException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    }
  }

  void _continueToHome() {
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.emergency),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: _loadGuardians, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (_guardians.isEmpty) {
      return const Center(
        child: Text(
          'No guardians yet. Add at least one person you trust.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      itemCount: _guardians.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final guardian = _guardians[index];
        return AppCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: const Icon(Icons.person, color: AppColors.secondary),
            ),
            title: Text(guardian.name),
            subtitle: Text('${guardian.relation} • ${guardian.phone}'),
            trailing: IconButton(
              tooltip: 'Remove',
              onPressed: () => _removeGuardian(guardian),
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.emergency,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guardian Setup')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose your trusted guardians',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Guardians get your alerts and live location during an '
                'emergency. You can change them later.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Expanded(child: _buildList()),
              const SizedBox(height: 12),
              AppButton(
                label: 'Add Guardian',
                icon: Icons.person_add_alt_1,
                filled: false,
                onPressed: _addGuardian,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Continue to Home',
                icon: Icons.arrow_forward,
                onPressed: _continueToHome,
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  onPressed: _continueToHome,
                  child: const Text('Skip for now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog that owns its text controllers and disposes them itself.
class _AddGuardianDialog extends StatefulWidget {
  const _AddGuardianDialog();

  @override
  State<_AddGuardianDialog> createState() => _AddGuardianDialogState();
}

class _AddGuardianDialogState extends State<_AddGuardianDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter name and phone number.')),
      );
      return;
    }
    Navigator.pop(
      context,
      Guardian(id: '', name: name, relation: 'Guardian', phone: phone),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add guardian'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'e.g. Mother',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
