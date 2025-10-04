import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:csv/csv.dart';
import 'dart:io';

import '../models/wellness_score.dart';

class AnalyticsService {
  static const String _dbName = 'wellness_analytics.db';
  static const String _scoresTable = 'daily_scores';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    // Initialize database
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, _dbName);

    return await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_scoresTable(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date INTEGER NOT NULL,
            breakScore REAL NOT NULL,
            waterScore REAL NOT NULL,
            exerciseScore REAL NOT NULL,
            postureScore REAL NOT NULL
          )
        ''');

        // Create index on date for faster queries
        await db.execute(
          'CREATE UNIQUE INDEX idx_daily_scores_date ON $_scoresTable (date)'
        );
      },
    );
  }

  // Save a daily wellness score
  Future<void> saveDailyScore(DailyWellnessScore score) async {
    final db = await database;

    // Convert date to YYYYMMDD format for easy querying
    final dateInt = _dateToInt(score.date);

    try {
      await db.insert(
        _scoresTable,
        {
          'date': dateInt,
          'breakScore': score.breakScore,
          'waterScore': score.waterScore,
          'exerciseScore': score.exerciseScore,
          'postureScore': score.postureScore,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('Error saving daily score: $e');
      throw Exception('Failed to save wellness score');
    }
  }

  // Get a single day's score
  Future<DailyWellnessScore?> getDailyScore(DateTime date) async {
    final db = await database;
    final dateInt = _dateToInt(date);

    try {
      final results = await db.query(
        _scoresTable,
        where: 'date = ?',
        whereArgs: [dateInt],
      );

      if (results.isEmpty) {
        return null;
      }

      return _mapToScore(results.first);
    } catch (e) {
      debugPrint('Error retrieving daily score: $e');
      return null;
    }
  }

  // Get scores for a date range
  Future<List<DailyWellnessScore>> getScoresForRange(
    DateTime start,
    DateTime end
  ) async {
    final db = await database;
    final startInt = _dateToInt(start);
    final endInt = _dateToInt(end);

    try {
      final results = await db.query(
        _scoresTable,
        where: 'date >= ? AND date <= ?',
        whereArgs: [startInt, endInt],
        orderBy: 'date ASC',
      );

      return results.map((row) => _mapToScore(row)).toList();
    } catch (e) {
      debugPrint('Error retrieving scores for range: $e');
      return [];
    }
  }

  // Get today's wellness score, calculating if needed
  Future<DailyWellnessScore> getTodayScore() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Try to get saved score first
    final savedScore = await getDailyScore(today);
    if (savedScore != null) {
      return savedScore;
    }

    // Calculate today's score
    return await _calculateTodayScore();
  }

  // Calculate today's score from various app metrics
  Future<DailyWellnessScore> _calculateTodayScore() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    try {
      final prefs = await SharedPreferences.getInstance();

      // Break score calculation
      final breakGoalMinutes = prefs.getInt('break_goal_minutes') ?? 60;
      final breakTakenMinutes = prefs.getInt('break_taken_minutes_today') ?? 0;
      final breakScore = (breakTakenMinutes / breakGoalMinutes * 100).clamp(0.0, 100.0);

      // Water score calculation
      final waterGoalMl = prefs.getInt('water_target') ?? 2500;
      final waterIntakeMl = prefs.getInt('water_intake_today') ?? 0;
      final waterScore = (waterIntakeMl / waterGoalMl * 100).clamp(0.0, 100.0);

      // Exercise score calculation
      final exerciseGoalMinutes = prefs.getInt('exercise_goal_minutes') ?? 20;
      final exerciseDoneMinutes = prefs.getInt('exercise_done_minutes_today') ?? 0;
      final exerciseScore = (exerciseDoneMinutes / exerciseGoalMinutes * 100).clamp(0.0, 100.0);

      // Posture score calculation (more complex, using placeholder)
      // In a real implementation, this would use data from posture monitoring sessions
      final postureSessionMinutes = prefs.getInt('posture_session_minutes_today') ?? 0;
      final postureIssuesCount = prefs.getInt('posture_issues_today') ?? 0;

      double postureScore;
      if (postureSessionMinutes == 0) {
        postureScore = 0; // No posture monitoring today
      } else {
        // Lower score for more issues detected
        final issuesPerHour = postureIssuesCount / (postureSessionMinutes / 60);
        postureScore = (100 - (issuesPerHour * 5)).clamp(0.0, 100.0);
      }

      // Create and save score
      final score = DailyWellnessScore(
        date: today,
        breakScore: breakScore,
        waterScore: waterScore,
        exerciseScore: exerciseScore,
        postureScore: postureScore,
      );

      await saveDailyScore(score);
      return score;
    } catch (e) {
      debugPrint('Error calculating today\'s score: $e');
      return DailyWellnessScore.zero(today);
    }
  }

  // Get weekly wellness summary
  Future<WeeklyWellnessSummary> getWeeklySummary({DateTime? date}) async {
    final targetDate = date ?? DateTime.now();
    final weekStart = _getStartOfWeek(targetDate);
    final weekEnd = weekStart.add(const Duration(days: 6));

    final dailyScores = await getScoresForRange(weekStart, weekEnd);

    // Fill in missing days with zeros
    final fullWeekScores = <DailyWellnessScore>[];
    for (var i = 0; i < 7; i++) {
      final currentDate = weekStart.add(Duration(days: i));

      // Look for a score for this date
      final matchingScores = dailyScores.where((score) =>
        score.date.year == currentDate.year &&
        score.date.month == currentDate.month &&
        score.date.day == currentDate.day
      ).toList();

      final existingScore = matchingScores.isNotEmpty ? matchingScores.first : null;

      if (existingScore != null) {
        fullWeekScores.add(existingScore);
      } else {
        fullWeekScores.add(DailyWellnessScore.zero(currentDate));
      }
    }

    return WeeklyWellnessSummary(
      weekStarting: weekStart,
      dailyScores: fullWeekScores,
    );
  }

  // Get monthly wellness summary
  Future<MonthlyWellnessSummary> getMonthlySummary({DateTime? date}) async {
    final targetDate = date ?? DateTime.now();
    final firstOfMonth = DateTime(targetDate.year, targetDate.month, 1);

    // Calculate the number of days in the month
    final lastOfMonth = DateTime(targetDate.year, targetDate.month + 1, 0);

    // Find the first day of the week containing the 1st of the month
    final firstWeekStart = _getStartOfWeek(firstOfMonth);

    // Calculate how many weeks we need to cover the month
    final weekCount = ((lastOfMonth.difference(firstWeekStart).inDays) / 7).ceil();

    final weeklySummaries = <WeeklyWellnessSummary>[];

    for (var i = 0; i < weekCount; i++) {
      final weekStart = firstWeekStart.add(Duration(days: i * 7));
      // Only include weeks that have at least one day in the target month
      if (weekStart.month == targetDate.month ||
          weekStart.add(const Duration(days: 6)).month == targetDate.month) {
        final weeklySummary = await getWeeklySummary(date: weekStart);
        weeklySummaries.add(weeklySummary);
      }
    }

    return MonthlyWellnessSummary(
      month: firstOfMonth,
      weeklySummaries: weeklySummaries,
    );
  }

  // Export analytics data as CSV
  Future<String> exportDataToCsv({DateTime? start, DateTime? end}) async {
    final startDate = start ?? DateTime.now().subtract(const Duration(days: 30));
    final endDate = end ?? DateTime.now();

    final scores = await getScoresForRange(startDate, endDate);

    // Create CSV data
    final csvData = [
      ['Date', 'Break Score', 'Water Score', 'Exercise Score', 'Posture Score', 'Overall Score'],
      ...scores.map((score) => [
        score.formattedDate,
        score.breakScore.toStringAsFixed(1),
        score.waterScore.toStringAsFixed(1),
        score.exerciseScore.toStringAsFixed(1),
        score.postureScore.toStringAsFixed(1),
        score.overallScore.toStringAsFixed(1),
      ]),
    ];

    final csvString = const ListToCsvConverter().convert(csvData);

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final filename = 'wellness_data_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${directory.path}/$filename');

    await file.writeAsString(csvString);

    return file.path;
  }

  // Helpers
  int _dateToInt(DateTime date) {
    // Format as YYYYMMDD for easy sorting and comparison
    return date.year * 10000 + date.month * 100 + date.day;
  }

  DateTime _intToDate(int dateInt) {
    final year = dateInt ~/ 10000;
    final month = (dateInt % 10000) ~/ 100;
    final day = dateInt % 100;
    return DateTime(year, month, day);
  }

  DailyWellnessScore _mapToScore(Map<String, dynamic> map) {
    final dateInt = map['date'] as int;
    final date = _intToDate(dateInt);

    return DailyWellnessScore(
      date: date,
      breakScore: map['breakScore'] as double,
      waterScore: map['waterScore'] as double,
      exerciseScore: map['exerciseScore'] as double,
      postureScore: map['postureScore'] as double,
    );
  }

  DateTime _getStartOfWeek(DateTime date) {
    // Assuming weeks start on Monday (ISO-8601 standard)
    // Monday: 1, Sunday: 7
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }
}
