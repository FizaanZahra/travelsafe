import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/backend.dart';
import '../../core/services/services.dart';

/// Purpose: countdown timer for a journey. Starting it saves a journey in
/// the database. When the timer ends, the journey is marked "alert_raised".
class SafetyTimerPage extends StatefulWidget {
  final int initialMinutes;

  const SafetyTimerPage({super.key, this.initialMinutes = 30});

  @override
  State<SafetyTimerPage> createState() => _SafetyTimerPageState();
}

class _SafetyTimerPageState extends State<SafetyTimerPage> {
  Timer? _timer;
  late int _secondsRemaining;
  bool _isRunning = false;
  bool _isStarting = false;
  String? _journeyId;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.initialMinutes * 60;
  }

  String get _formattedTime {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _startTimer() async {
    if (_isRunning || _isStarting) return;
    setState(() => _isStarting = true);

    try {
      final journey = await backend.startJourney(
        from: 'Start point',
        to: 'Destination',
        timerMinutes: widget.initialMinutes,
      );
      _journeyId = journey.id;
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _isStarting = false);
      _showMessage(error.message);
      return;
    }

    if (!mounted) return;
    setState(() {
      _isStarting = false;
      _isRunning = true;
      _secondsRemaining = widget.initialMinutes * 60;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (!mounted) return;
        setState(() {
          _secondsRemaining = 0;
          _isRunning = false;
        });
        _finishTimer();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  Future<void> _finishTimer() async {
    final journeyId = _journeyId;
    _journeyId = null;

    try {
      if (journeyId != null) {
        await backend.markJourneyAlert(journeyId);
      }
      _showMessage('Safety timer finished. Your guardians were alerted.');
    } on BackendException catch (error) {
      _showMessage(error.message);
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = widget.initialMinutes * 60;
      _isRunning = false;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isRunning || _isStarting;

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Timer')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.timer_outlined,
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Safety timer',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _formattedTime,
                style: const TextStyle(
                  fontSize: 50,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: busy ? null : _startTimer,
                  child: Text(
                    _isStarting
                        ? 'Starting...'
                        : _isRunning
                            ? 'Timer Running'
                            : 'Start Timer',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _resetTimer,
                  child: const Text('Reset Timer'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Starting the timer saves a journey. When time runs out, '
                'the journey is marked as an alert.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
