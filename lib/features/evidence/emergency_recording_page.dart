import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';

/// Purpose: start and stop an emergency recording.
/// This is a demo timer: when you stop, one evidence item is saved to the
/// vault with the recorded length. Real audio/video capture needs device
/// permissions and comes in the next phase.
class EmergencyRecordingPage extends StatefulWidget {
  const EmergencyRecordingPage({super.key});

  @override
  State<EmergencyRecordingPage> createState() => _EmergencyRecordingPageState();
}

class _EmergencyRecordingPageState extends State<EmergencyRecordingPage> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isRecording = false;
  bool _isSaving = false;

  Future<void> _toggleRecording() async {
    if (_isSaving) return;

    if (_isRecording) {
      _timer?.cancel();
      setState(() {
        _isRecording = false;
        _isSaving = true;
      });

      try {
        await backend.saveEvidence(
          title: 'Emergency recording',
          type: 'audio',
          durationSeconds: _elapsedSeconds,
        );
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recording stopped. Evidence saved to your vault.')),
        );
      } on BackendException catch (error) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return;
    }

    setState(() {
      _elapsedSeconds = 0;
      _isRecording = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Recording'),
        backgroundColor: AppColors.emergency,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            Icon(
              _isRecording ? Icons.fiber_manual_record : Icons.mic_none,
              size: 90,
              color: AppColors.emergency,
            ),
            const SizedBox(height: 20),
            Text(
              _isRecording ? 'Recording...' : 'Ready to record',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              Formatters.stopwatch(_elapsedSeconds),
              style: const TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.bold,
                color: AppColors.emergency,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Recording is discreet. It does not show a loud alert on '
              'the screen.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const Spacer(),
            AppButton(
              label: _isSaving
                  ? 'Saving...'
                  : _isRecording
                      ? 'Stop Recording'
                      : 'Start Recording',
              icon: _isRecording ? Icons.stop : Icons.fiber_manual_record,
              backgroundColor: AppColors.emergency,
              onPressed: _isSaving ? null : _toggleRecording,
            ),
            const SizedBox(height: 16),
            const Text(
              'Demo: the timer works and the item is saved to your vault. '
              'Real audio/video capture needs device permissions and comes '
              'in the next phase.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
