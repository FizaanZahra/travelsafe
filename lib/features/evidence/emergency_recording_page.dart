import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';

/// Purpose: start and stop an emergency recording.
/// Demo timer only. Real audio/video capture needs device permissions
/// and is planned for Phase 7.
class EmergencyRecordingPage extends StatefulWidget {
  const EmergencyRecordingPage({super.key});

  @override
  State<EmergencyRecordingPage> createState() =>
      _EmergencyRecordingPageState();
}

class _EmergencyRecordingPageState extends State<EmergencyRecordingPage> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isRecording = false;

  void _toggleRecording() {
    if (_isRecording) {
      _timer?.cancel();
      setState(() => _isRecording = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recording stopped. Evidence saved (demo).'),
        ),
      );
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
              label: _isRecording ? 'Stop Recording' : 'Start Recording',
              icon: _isRecording ? Icons.stop : Icons.fiber_manual_record,
              backgroundColor: AppColors.emergency,
              onPressed: _toggleRecording,
            ),
            const SizedBox(height: 16),
            const Text(
              'Demo: the timer works, but real audio/video capture needs '
              'device permissions. Planned for Phase 7.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
