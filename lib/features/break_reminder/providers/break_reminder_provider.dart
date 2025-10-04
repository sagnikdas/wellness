import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/break_settings.dart';
import '../services/break_reminder_service.dart';
import '../services/workmanager_callback.dart';

class BreakReminderProvider extends ChangeNotifier {
  BreakReminderService? _service;
  late BreakSettings _settings;
  bool _isInitialized = false;

  // Getters
  BreakReminderService get service => _service!;
  BreakSettings get settings => _settings;
  bool get isInitialized => _isInitialized;
  bool get isActive => _service != null && !_service!.isPaused;
  bool get isOnBreak => _service != null && _service!.isOnBreak;

  // Timer state getters
  Duration get remainingWorkTime => _service?.remainingWorkTime ?? _settings.workDuration;
  Duration get remainingBreakTime => _service?.remainingBreakTime ?? _settings.breakDuration;
  double get workProgress {
    if (_service == null || _service!.isOnBreak) return 0.0;
    final total = _settings.workDuration.inSeconds;
    final remaining = _service!.remainingWorkTime.inSeconds;
    return (total - remaining) / total;
  }

  double get breakProgress {
    if (_service == null || !_service!.isOnBreak) return 0.0;
    final total = _settings.breakDuration.inSeconds;
    final remaining = _service!.remainingBreakTime.inSeconds;
    return (total - remaining) / total;
  }

  BreakReminderProvider() {
    _init();
  }

  Future<void> _init() async {
    await _loadSettings();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final int workMinutes = prefs.getInt('work_duration_minutes') ?? 50;
      final int breakMinutes = prefs.getInt('break_duration_minutes') ?? 10;
      final bool smartDetection = prefs.getBool('smart_detection_enabled') ?? false;
      final bool twentyTwentyEnabled = prefs.getBool('twenty_twenty_enabled') ?? false;
      final int sensitivity = prefs.getInt('sensitivity_level') ?? 5;

      // Work locations would need more complex storage, using empty list for now
      List<LocationPoint> workLocations = [];

      _settings = BreakSettings(
        workDuration: Duration(minutes: workMinutes),
        breakDuration: Duration(minutes: breakMinutes),
        smartDetectionEnabled: smartDetection,
        twentyTwentyTwentyEnabled: twentyTwentyEnabled,
        workLocations: workLocations,
        sensitivityLevel: sensitivity,
      );
    } catch (e) {
      debugPrint('Error loading break settings: $e');
      // Use default settings if there was an error
      _settings = BreakSettings.defaultSettings();
    }
  }

  Future<void> saveSettings(BreakSettings newSettings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('work_duration_minutes', newSettings.workDuration.inMinutes);
    await prefs.setInt('break_duration_minutes', newSettings.breakDuration.inMinutes);
    await prefs.setBool('smart_detection_enabled', newSettings.smartDetectionEnabled);
    await prefs.setBool('twenty_twenty_enabled', newSettings.twentyTwentyTwentyEnabled);
    await prefs.setInt('sensitivity_level', newSettings.sensitivityLevel);

    _settings = newSettings;

    // Update service if it's running
    if (_service != null) {
      stopBreakReminder();
      _service = BreakReminderService(settings: _settings);
      startBreakReminder();
    }

    // Register background tasks if needed
    if (newSettings.twentyTwentyTwentyEnabled) {
      registerBreakReminderTasks(
        workDurationMinutes: newSettings.workDuration.inMinutes,
        twentyTwentyEnabled: newSettings.twentyTwentyTwentyEnabled,
      );
    } else {
      cancelAllBreakTasks();
    }

    notifyListeners();
  }

  void startBreakReminder() {
    if (_service == null) {
      _service = BreakReminderService(settings: _settings);
    }
    _service!.startWorkTimer();
    notifyListeners();
  }

  void pauseBreakReminder() {
    _service?.pauseTimer();
    notifyListeners();
  }

  void resumeBreakReminder() {
    _service?.resumeTimer();
    notifyListeners();
  }

  void stopBreakReminder() {
    _service?.dispose();
    _service = null;
    notifyListeners();
  }

  void skipToBreak() {
    _service?.skipToBreak();
    notifyListeners();
  }

  void skipBreak() {
    _service?.skipBreak();
    notifyListeners();
  }

  void resetTimer() {
    _service?.resetTimer();
    notifyListeners();
  }

  // Temporary implementations of methods that were relying on workmanager
  void registerBreakReminderTasks({
    required int workDurationMinutes,
    required bool twentyTwentyEnabled,
  }) {
    // Temporarily disabled due to workmanager issues
    debugPrint('Break reminder tasks registration temporarily disabled');
  }

  void cancelAllBreakTasks() {
    // Temporarily disabled due to workmanager issues
    debugPrint('Break tasks cancellation temporarily disabled');
  }

  @override
  void dispose() {
    _service?.dispose();
    super.dispose();
  }
}
