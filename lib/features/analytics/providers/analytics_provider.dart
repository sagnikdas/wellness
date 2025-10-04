import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/wellness_score.dart';
import '../services/analytics_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _service = AnalyticsService();

  DailyWellnessScore? _todayScore;
  WeeklyWellnessSummary? _weeklyData;
  MonthlyWellnessSummary? _monthlyData;
  List<DailyWellnessScore> _historicalScores = [];

  bool _isLoading = true;
  bool _isExporting = false;
  String? _exportError;

  // Getters
  DailyWellnessScore? get todayScore => _todayScore;
  WeeklyWellnessSummary? get weeklyData => _weeklyData;
  MonthlyWellnessSummary? get monthlyData => _monthlyData;
  List<DailyWellnessScore> get historicalScores => _historicalScores;
  bool get isLoading => _isLoading;
  bool get isExporting => _isExporting;
  String? get exportError => _exportError;

  AnalyticsProvider() {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    await _loadTodayData();
    await _loadWeeklyData();
    await _loadMonthlyData();
    await _loadHistoricalData();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadTodayData() async {
    try {
      _todayScore = await _service.getTodayScore();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading today\'s wellness score: $e');
    }
  }

  Future<void> _loadWeeklyData() async {
    try {
      _weeklyData = await _service.getWeeklySummary();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading weekly wellness data: $e');
    }
  }

  Future<void> _loadMonthlyData() async {
    try {
      _monthlyData = await _service.getMonthlySummary();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading monthly wellness data: $e');
    }
  }

  Future<void> _loadHistoricalData() async {
    try {
      // Load last 30 days of data
      final today = DateTime.now();
      final thirtyDaysAgo = today.subtract(const Duration(days: 30));
      _historicalScores = await _service.getScoresForRange(thirtyDaysAgo, today);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading historical wellness data: $e');
    }
  }

  // Update the wellness score metrics
  Future<void> updateScoreMetrics({
    double? breakScore,
    double? waterScore,
    double? exerciseScore,
    double? postureScore,
  }) async {
    if (_todayScore == null) {
      await _loadTodayData();
      if (_todayScore == null) return;
    }

    // Create updated score
    final updatedScore = DailyWellnessScore(
      date: _todayScore!.date,
      breakScore: breakScore ?? _todayScore!.breakScore,
      waterScore: waterScore ?? _todayScore!.waterScore,
      exerciseScore: exerciseScore ?? _todayScore!.exerciseScore,
      postureScore: postureScore ?? _todayScore!.postureScore,
    );

    // Save updated score
    try {
      await _service.saveDailyScore(updatedScore);
      _todayScore = updatedScore;

      // Update collections that might contain today's data
      await _loadWeeklyData();
      await _loadMonthlyData();
      await _loadHistoricalData();

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating wellness score: $e');
    }
  }

  // Get data for a specific week
  Future<void> loadDataForWeek(DateTime weekStartDate) async {
    _isLoading = true;
    notifyListeners();

    try {
      _weeklyData = await _service.getWeeklySummary(date: weekStartDate);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading data for week: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get data for a specific month
  Future<void> loadDataForMonth(DateTime monthDate) async {
    _isLoading = true;
    notifyListeners();

    try {
      _monthlyData = await _service.getMonthlySummary(date: monthDate);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading data for month: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Export and share data as CSV
  Future<void> exportAndShareData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _isExporting = true;
    _exportError = null;
    notifyListeners();

    try {
      final filePath = await _service.exportDataToCsv(
        start: startDate,
        end: endDate,
      );

      // Share the file
      final file = XFile(filePath);
      await Share.shareXFiles(
        [file],
        subject: 'Wellness App Data Export',
        text: 'Here is your wellness data export.',
      );
    } catch (e) {
      _exportError = 'Failed to export data: ${e.toString()}';
      debugPrint('Error exporting data: $e');
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  // Refresh all analytics data
  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();

    await _loadTodayData();
    await _loadWeeklyData();
    await _loadMonthlyData();
    await _loadHistoricalData();

    _isLoading = false;
    notifyListeners();
  }
}
