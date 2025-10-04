import 'package:intl/intl.dart';

class DailyWellnessScore {
  final DateTime date;
  final double breakScore;  // 0-100
  final double waterScore;  // 0-100
  final double exerciseScore;  // 0-100
  final double postureScore;  // 0-100

  DailyWellnessScore({
    required this.date,
    required this.breakScore,
    required this.waterScore,
    required this.exerciseScore,
    required this.postureScore,
  });

  // Calculate the overall wellness score using the specified formula
  double get overallScore {
    return (breakScore * 0.3) +
           (waterScore * 0.25) +
           (exerciseScore * 0.25) +
           (postureScore * 0.2);
  }

  // Format the date as a readable string
  String get formattedDate => DateFormat('MMM d, yyyy').format(date);

  // Short date format for charts
  String get shortDate => DateFormat('MM/dd').format(date);

  // Check if this score is from today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }

  // Create a DailyWellnessScore with all zeros
  factory DailyWellnessScore.zero(DateTime date) {
    return DailyWellnessScore(
      date: date,
      breakScore: 0,
      waterScore: 0,
      exerciseScore: 0,
      postureScore: 0,
    );
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'date': date.millisecondsSinceEpoch,
      'breakScore': breakScore,
      'waterScore': waterScore,
      'exerciseScore': exerciseScore,
      'postureScore': postureScore,
    };
  }

  // Create from JSON
  factory DailyWellnessScore.fromJson(Map<String, dynamic> json) {
    return DailyWellnessScore(
      date: DateTime.fromMillisecondsSinceEpoch(json['date']),
      breakScore: json['breakScore'],
      waterScore: json['waterScore'],
      exerciseScore: json['exerciseScore'],
      postureScore: json['postureScore'],
    );
  }
}

class WeeklyWellnessSummary {
  final DateTime weekStarting;
  final List<DailyWellnessScore> dailyScores;

  WeeklyWellnessSummary({
    required this.weekStarting,
    required this.dailyScores,
  });

  // Get the average overall score for the week
  double get averageOverallScore {
    if (dailyScores.isEmpty) return 0;

    final sum = dailyScores.fold<double>(
      0, (sum, score) => sum + score.overallScore);
    return sum / dailyScores.length;
  }

  // Get the week range as a string
  String get weekRangeString {
    final endOfWeek = weekStarting.add(const Duration(days: 6));
    final startFormat = DateFormat('MMM d');
    final endFormat = DateFormat('MMM d, yyyy');

    return '${startFormat.format(weekStarting)} - ${endFormat.format(endOfWeek)}';
  }

  // Check if this week is the current week
  bool get isCurrentWeek {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = _getStartOfWeek(today);

    return weekStarting.year == startOfWeek.year &&
           weekStarting.month == startOfWeek.month &&
           weekStarting.day == startOfWeek.day;
  }

  // Helper to get start of week for any date
  static DateTime _getStartOfWeek(DateTime date) {
    // Assuming weeks start on Monday (can adjust as needed)
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }
}

class MonthlyWellnessSummary {
  final DateTime month;
  final List<WeeklyWellnessSummary> weeklySummaries;

  MonthlyWellnessSummary({
    required this.month,
    required this.weeklySummaries,
  });

  // Get the average overall score for the month
  double get averageOverallScore {
    if (weeklySummaries.isEmpty) return 0;

    final allDailyScores = weeklySummaries
        .expand((weekly) => weekly.dailyScores)
        .toList();

    if (allDailyScores.isEmpty) return 0;

    final sum = allDailyScores.fold<double>(
      0, (sum, score) => sum + score.overallScore);
    return sum / allDailyScores.length;
  }

  // Get the month as a string
  String get monthString => DateFormat('MMMM yyyy').format(month);

  // Check if this is the current month
  bool get isCurrentMonth {
    final now = DateTime.now();
    return month.year == now.year && month.month == now.month;
  }
}
