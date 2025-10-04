import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class WaterIntake {
  final DateTime timestamp;
  final int milliliters;

  WaterIntake({
    required this.timestamp,
    required this.milliliters,
  });

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.millisecondsSinceEpoch,
      'milliliters': milliliters,
    };
  }

  factory WaterIntake.fromMap(Map<String, dynamic> map) {
    return WaterIntake(
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      milliliters: map['milliliters'],
    );
  }

  String get formattedTime => DateFormat('HH:mm').format(timestamp);
}

class DailyWaterIntake {
  final DateTime date;
  final List<WaterIntake> intakes;
  final int targetMilliliters;

  DailyWaterIntake({
    required this.date,
    required this.intakes,
    required this.targetMilliliters,
  });

  int get totalMilliliters {
    return intakes.fold(0, (sum, intake) => sum + intake.milliliters);
  }

  double get completionPercentage {
    if (targetMilliliters == 0) return 0;
    return (totalMilliliters / targetMilliliters).clamp(0.0, 1.0);
  }

  bool get isCompleted {
    return totalMilliliters >= targetMilliliters;
  }

  String get dateFormatted {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.millisecondsSinceEpoch,
      'intakes': intakes.map((intake) => intake.toMap()).toList(),
      'targetMilliliters': targetMilliliters,
    };
  }

  factory DailyWaterIntake.fromMap(Map<String, dynamic> map) {
    return DailyWaterIntake(
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      intakes: (map['intakes'] as List)
          .map((intake) => WaterIntake.fromMap(intake))
          .toList(),
      targetMilliliters: map['targetMilliliters'],
    );
  }

  factory DailyWaterIntake.today(int targetMilliliters) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return DailyWaterIntake(
      date: today,
      intakes: [],
      targetMilliliters: targetMilliliters,
    );
  }
}
