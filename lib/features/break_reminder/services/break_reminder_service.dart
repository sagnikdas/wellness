import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../../../shared/services/notification_service.dart';
import '../models/break_settings.dart';

class BreakReminderService extends ChangeNotifier {
  Timer? _workTimer;
  Timer? _breakTimer;
  Timer? _twentyTwentyTimer;

  final BreakSettings settings;
  final NotificationService _notificationService = NotificationService();

  bool _isOnBreak = false;
  bool _isPaused = false;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;

  // Remaining time tracking
  Duration _remainingWorkTime = Duration.zero;
  Duration _remainingBreakTime = Duration.zero;

  // Status getters
  bool get isOnBreak => _isOnBreak;
  bool get isPaused => _isPaused;
  Duration get remainingWorkTime => _remainingWorkTime;
  Duration get remainingBreakTime => _remainingBreakTime;

  BreakReminderService({required this.settings}) {
    _remainingWorkTime = settings.workDuration;
    _remainingBreakTime = settings.breakDuration;

    if (settings.smartDetectionEnabled) {
      _setupAccelerometerListener();
    }
  }

  void startWorkTimer() {
    _cancelWorkTimer();
    _isOnBreak = false;
    _isPaused = false;
    _remainingWorkTime = settings.workDuration;

    // Update the remaining time every second
    _workTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingWorkTime > Duration.zero) {
        _remainingWorkTime -= const Duration(seconds: 1);
        notifyListeners();
      } else {
        _startBreak();
      }
    });

    // Start 20-20-20 rule timer if enabled
    if (settings.twentyTwentyTwentyEnabled) {
      _startTwentyTwentyTimer();
    }

    notifyListeners();
  }

  void _startBreak() {
    _cancelWorkTimer();
    _isOnBreak = true;
    _remainingBreakTime = settings.breakDuration;

    // Show break notification
    _notificationService.showNotification(
      id: 1,
      title: 'Time for a break!',
      body: 'Take a ${settings.breakDuration.inMinutes}-minute break to refresh your mind and body.',
    );

    // Start break timer
    _breakTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingBreakTime > Duration.zero) {
        _remainingBreakTime -= const Duration(seconds: 1);
        notifyListeners();
      } else {
        // Break is over, start work timer again
        _notificationService.showNotification(
          id: 2,
          title: 'Break is over',
          body: 'Time to get back to work!',
        );
        startWorkTimer();
      }
    });

    notifyListeners();
  }

  void _startTwentyTwentyTimer() {
    _twentyTwentyTimer = Timer.periodic(const Duration(minutes: 20), (timer) {
      _notificationService.showNotification(
        id: 3,
        title: '20-20-20 Rule Reminder',
        body: 'Look at something 20 feet away for 20 seconds to reduce eye strain.',
      );
    });
  }

  void pauseTimer() {
    if (_isOnBreak) {
      _breakTimer?.cancel();
    } else {
      _workTimer?.cancel();
    }
    _isPaused = true;
    notifyListeners();
  }

  void resumeTimer() {
    if (_isPaused) {
      if (_isOnBreak) {
        _breakTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (_remainingBreakTime > Duration.zero) {
            _remainingBreakTime -= const Duration(seconds: 1);
            notifyListeners();
          } else {
            // Break is over, start work timer again
            startWorkTimer();
          }
        });
      } else {
        _workTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (_remainingWorkTime > Duration.zero) {
            _remainingWorkTime -= const Duration(seconds: 1);
            notifyListeners();
          } else {
            _startBreak();
          }
        });
      }
      _isPaused = false;
      notifyListeners();
    }
  }

  void resetTimer() {
    _cancelWorkTimer();
    _cancelBreakTimer();
    _remainingWorkTime = settings.workDuration;
    _remainingBreakTime = settings.breakDuration;
    _isOnBreak = false;
    _isPaused = false;
    notifyListeners();
  }

  void skipBreak() {
    if (_isOnBreak) {
      _cancelBreakTimer();
      startWorkTimer();
    }
  }

  void skipToBreak() {
    if (!_isOnBreak) {
      _cancelWorkTimer();
      _startBreak();
    }
  }

  Future<bool> _isUserInWorkLocation() async {
    if (settings.workLocations.isEmpty) return true;

    try {
      final position = await Geolocator.getCurrentPosition();

      for (final location in settings.workLocations) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          location.latitude,
          location.longitude
        );

        // If within 100 meters of a work location
        if (distance < 100) {
          return true;
        }
      }

      return false;
    } catch (e) {
      debugPrint('Error getting location: $e');
      // Default to true if we can't get location
      return true;
    }
  }

  bool _isUserInPresentation() {
    // This would be a more complex implementation based on accelerometer data
    // For now, we'll return a placeholder implementation
    return false;
  }

  void _setupAccelerometerListener() {
    // Listen to accelerometer to detect if user is actively using device
    _accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      // Simple algorithm to detect movement
      // Could be enhanced with more sophisticated activity recognition
      final movement = event.x.abs() + event.y.abs() + event.z.abs();

      // Sensitivity threshold based on settings.sensitivityLevel (1-10)
      final threshold = 0.5 + (settings.sensitivityLevel * 0.2);

      if (movement > threshold && _isPaused) {
        // If there's movement and timer is paused, auto-resume
        resumeTimer();
      } else if (movement < threshold && !_isPaused && !_isOnBreak) {
        // If no movement detected for a while and not already on break
        // This would need additional logic to prevent false triggers
        // Perhaps track low movement over time
      }
    });
  }

  void _cancelWorkTimer() {
    _workTimer?.cancel();
    _workTimer = null;
    _twentyTwentyTimer?.cancel();
    _twentyTwentyTimer = null;
  }

  void _cancelBreakTimer() {
    _breakTimer?.cancel();
    _breakTimer = null;
  }

  @override
  void dispose() {
    _cancelWorkTimer();
    _cancelBreakTimer();
    _accelerometerSubscription?.cancel();
    super.dispose();
  }
}
