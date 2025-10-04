import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../models/water_intake.dart';

class WaterTrackerService {
  static const String _dailyWaterKey = 'daily_water_intake';
  static const String _waterHistoryKey = 'water_history';
  static const int _defaultTargetMilliliters = 2500; // Default 2.5L per day

  // Cache the current day's water intake
  DailyWaterIntake? _todayIntake;
  List<DailyWaterIntake> _history = [];

  // Get today's water intake
  Future<DailyWaterIntake> getTodayWaterIntake() async {
    if (_todayIntake != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Check if cached intake is for today
      if (_todayIntake!.date == today) {
        return _todayIntake!;
      }
    }

    // Load from storage
    final prefs = await SharedPreferences.getInstance();
    final targetMilliliters = prefs.getInt('water_target') ?? _defaultTargetMilliliters;

    try {
      final jsonData = prefs.getString(_dailyWaterKey);
      if (jsonData != null) {
        final map = json.decode(jsonData) as Map<String, dynamic>;
        final intake = DailyWaterIntake.fromMap(map);

        // Check if the stored intake is for today
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final intakeDate = DateTime(intake.date.year, intake.date.month, intake.date.day);

        if (intakeDate == today) {
          _todayIntake = intake;
          return intake;
        }

        // If not for today, archive it to history and create new one
        await _archivePreviousDay(intake);
      }
    } catch (e) {
      debugPrint('Error loading water intake: $e');
    }

    // Create a new entry for today
    _todayIntake = DailyWaterIntake.today(targetMilliliters);
    return _todayIntake!;
  }

  // Add a new water intake entry
  Future<DailyWaterIntake> addWaterIntake(int milliliters) async {
    final today = await getTodayWaterIntake();

    final newIntake = WaterIntake(
      timestamp: DateTime.now(),
      milliliters: milliliters,
    );

    final updatedIntakes = [...today.intakes, newIntake];

    _todayIntake = DailyWaterIntake(
      date: today.date,
      intakes: updatedIntakes,
      targetMilliliters: today.targetMilliliters,
    );

    // Save to storage
    await _saveCurrentIntake();

    // Check if we've reached the daily goal, show notification if first time
    if (_todayIntake!.isCompleted && today.intakes.length < _todayIntake!.intakes.length) {
      // Notification would be triggered here
    }

    return _todayIntake!;
  }

  // Remove a water intake entry
  Future<DailyWaterIntake> removeWaterIntake(int index) async {
    final today = await getTodayWaterIntake();

    if (index < 0 || index >= today.intakes.length) {
      return today;
    }

    final updatedIntakes = [...today.intakes];
    updatedIntakes.removeAt(index);

    _todayIntake = DailyWaterIntake(
      date: today.date,
      intakes: updatedIntakes,
      targetMilliliters: today.targetMilliliters,
    );

    // Save to storage
    await _saveCurrentIntake();

    return _todayIntake!;
  }

  // Update the daily target
  Future<DailyWaterIntake> updateWaterTarget(int targetMilliliters) async {
    final today = await getTodayWaterIntake();

    _todayIntake = DailyWaterIntake(
      date: today.date,
      intakes: today.intakes,
      targetMilliliters: targetMilliliters,
    );

    // Save target to preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('water_target', targetMilliliters);

    // Save updated intake
    await _saveCurrentIntake();

    return _todayIntake!;
  }

  // Get water intake history for the past days
  Future<List<DailyWaterIntake>> getWaterHistory({int days = 7}) async {
    if (_history.isEmpty) {
      await _loadHistory();
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Add today's data if we have it
    final result = <DailyWaterIntake>[];
    if (_todayIntake != null) {
      result.add(_todayIntake!);
    }

    // Filter and add history items
    for (final item in _history) {
      final itemDate = DateTime(item.date.year, item.date.month, item.date.day);
      final difference = today.difference(itemDate).inDays;

      if (difference > 0 && difference <= days) {
        result.add(item);
      }

      // Stop once we have enough days
      if (result.length >= days) {
        break;
      }
    }

    return result;
  }

  // Get weather data to adjust water intake recommendation
  Future<double> getWeatherAdjustedWaterTarget() async {
    try {
      // This would use a real API in production code
      // For now, just return a mock adjustment factor
      // In a real implementation, we'd use location data and a weather API

      // Mock values: 1.0 = normal, >1.0 = hotter (drink more), <1.0 = cooler (drink less)
      return 1.0;
    } catch (e) {
      debugPrint('Error fetching weather data: $e');
      return 1.0; // Default to no adjustment on error
    }
  }

  // Private methods
  Future<void> _saveCurrentIntake() async {
    if (_todayIntake == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = json.encode(_todayIntake!.toMap());
      await prefs.setString(_dailyWaterKey, jsonData);
    } catch (e) {
      debugPrint('Error saving water intake: $e');
    }
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = prefs.getString(_waterHistoryKey);

      if (jsonData != null) {
        final List<dynamic> historyList = json.decode(jsonData);
        _history = historyList
            .map((item) => DailyWaterIntake.fromMap(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading water history: $e');
      _history = [];
    }
  }

  Future<void> _archivePreviousDay(DailyWaterIntake previousDay) async {
    // Load existing history
    if (_history.isEmpty) {
      await _loadHistory();
    }

    // Add previous day to history
    _history.insert(0, previousDay);

    // Trim history to keep only last 30 days
    if (_history.length > 30) {
      _history = _history.sublist(0, 30);
    }

    // Save updated history
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = json.encode(
        _history.map((item) => item.toMap()).toList(),
      );
      await prefs.setString(_waterHistoryKey, historyJson);
    } catch (e) {
      debugPrint('Error saving water history: $e');
    }
  }
}
