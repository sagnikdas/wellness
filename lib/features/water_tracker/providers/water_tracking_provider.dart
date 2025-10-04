import 'package:flutter/material.dart';
import '../models/water_intake.dart';
import '../services/water_tracker_service.dart';

class WaterTrackingProvider extends ChangeNotifier {
  final WaterTrackerService _service = WaterTrackerService();
  DailyWaterIntake? _todayIntake;
  List<DailyWaterIntake> _history = [];
  bool _isLoading = true;

  // Getters
  DailyWaterIntake? get todayIntake => _todayIntake;
  List<DailyWaterIntake> get history => _history;
  bool get isLoading => _isLoading;
  int get currentAmount => _todayIntake?.totalMilliliters ?? 0;
  int get targetAmount => _todayIntake?.targetMilliliters ?? 2500;
  double get percentage => _todayIntake?.completionPercentage ?? 0.0;
  bool get goalAchieved => _todayIntake?.isCompleted ?? false;

  WaterTrackingProvider() {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    await _loadTodayData();
    await _loadHistoryData();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadTodayData() async {
    try {
      final todayData = await _service.getTodayWaterIntake();
      _todayIntake = todayData;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading today\'s water intake data: $e');
    }
  }

  Future<void> _loadHistoryData() async {
    try {
      _history = await _service.getWaterHistory(days: 7);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading water intake history: $e');
    }
  }

  Future<void> addWaterIntake(int milliliters) async {
    try {
      _todayIntake = await _service.addWaterIntake(milliliters);

      // Update history to include today's data
      await _loadHistoryData();

      notifyListeners();
    } catch (e) {
      debugPrint('Error adding water intake: $e');
    }
  }

  Future<void> removeWaterIntake(int index) async {
    try {
      _todayIntake = await _service.removeWaterIntake(index);

      // Update history to include today's data
      await _loadHistoryData();

      notifyListeners();
    } catch (e) {
      debugPrint('Error removing water intake: $e');
    }
  }

  Future<void> updateWaterTarget(int targetMilliliters) async {
    try {
      _todayIntake = await _service.updateWaterTarget(targetMilliliters);
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating water target: $e');
    }
  }

  Future<void> refreshData() async {
    await _loadTodayData();
    await _loadHistoryData();
  }

  // Get weather-adjusted water recommendation
  Future<int> getWeatherAdjustedTarget() async {
    try {
      final adjustmentFactor = await _service.getWeatherAdjustedWaterTarget();

      // Apply the adjustment to the base target
      final baseTarget = _todayIntake?.targetMilliliters ?? 2500;
      return (baseTarget * adjustmentFactor).round();
    } catch (e) {
      debugPrint('Error getting weather-adjusted target: $e');
      return _todayIntake?.targetMilliliters ?? 2500;
    }
  }
}
