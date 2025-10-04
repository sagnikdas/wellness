class AppConstants {
  // App Information
  static const String appName = 'Wellness';
  static const String appVersion = '1.0.0';

  // Feature Constants
  static const int defaultWaterTargetMl = 2500; // Default daily water target
  static const int minWaterTarget = 1500; // Minimum daily water target
  static const int maxWaterTarget = 4000; // Maximum daily water target

  static const int defaultWorkDurationMinutes = 50; // Default work duration
  static const int defaultBreakDurationMinutes = 10; // Default break duration

  static const int minWorkDuration = 5; // Minimum work duration in minutes
  static const int maxWorkDuration = 120; // Maximum work duration in minutes
  static const int minBreakDuration = 1; // Minimum break duration in minutes
  static const int maxBreakDuration = 60; // Maximum break duration in minutes

  // Hive Box Names
  static const String exerciseCompletionsBox = 'exercise_completions';
  static const String userPreferencesBox = 'user_preferences';
  static const String waterTrackingBox = 'water_tracking';

  // Local Storage Keys
  static const String themePreferenceKey = 'theme_mode';
  static const String waterTargetKey = 'water_target';
  static const String workDurationKey = 'work_duration_minutes';
  static const String breakDurationKey = 'break_duration_minutes';
  static const String smartDetectionKey = 'smart_detection_enabled';
  static const String twentyTwentyEnabledKey = 'twenty_twenty_enabled';
  static const String sensitivityLevelKey = 'sensitivity_level';

  // Notification IDs
  static const int breakReminderNotificationId = 1;
  static const int breakOverNotificationId = 2;
  static const int twentyTwentyRuleNotificationId = 3;
  static const int waterReminderNotificationId = 4;
  static const int postureAlertNotificationId = 5;

  // Notification Channels
  static const String breakChannelId = 'break_reminder_channel';
  static const String waterChannelId = 'water_reminder_channel';
  static const String postureChannelId = 'posture_alert_channel';

  // Workmanager Task Names
  static const String breakReminderTask = 'breakReminderTask';
  static const String twentyTwentyTask = 'twentyTwentyTwentyTask';

  // Analytics Calculation Constants
  static const double breakScoreWeight = 0.3;
  static const double waterScoreWeight = 0.25;
  static const double exerciseScoreWeight = 0.25;
  static const double postureScoreWeight = 0.2;
}

