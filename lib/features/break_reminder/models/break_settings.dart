import 'package:hive/hive.dart';

class LocationPoint {
  final double latitude;
  final double longitude;
  final String name;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.name
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationPoint &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'name': name,
    };
  }

  factory LocationPoint.fromMap(Map<String, dynamic> map) {
    return LocationPoint(
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      name: map['name'] as String,
    );
  }
}

class BreakSettings {
  final Duration workDuration;
  final Duration breakDuration;
  final bool smartDetectionEnabled;
  final bool twentyTwentyTwentyEnabled;
  final List<LocationPoint> workLocations;
  final int sensitivityLevel;

  BreakSettings({
    required this.workDuration,
    required this.breakDuration,
    this.smartDetectionEnabled = false,
    this.twentyTwentyTwentyEnabled = false,
    required this.workLocations,
    this.sensitivityLevel = 5,
  });

  // Create a copy with modified fields
  BreakSettings copyWith({
    Duration? workDuration,
    Duration? breakDuration,
    bool? smartDetectionEnabled,
    bool? twentyTwentyTwentyEnabled,
    List<LocationPoint>? workLocations,
    int? sensitivityLevel,
  }) {
    return BreakSettings(
      workDuration: workDuration ?? this.workDuration,
      breakDuration: breakDuration ?? this.breakDuration,
      smartDetectionEnabled: smartDetectionEnabled ?? this.smartDetectionEnabled,
      twentyTwentyTwentyEnabled: twentyTwentyTwentyEnabled ?? this.twentyTwentyTwentyEnabled,
      workLocations: workLocations ?? this.workLocations,
      sensitivityLevel: sensitivityLevel ?? this.sensitivityLevel,
    );
  }

  // Default settings
  factory BreakSettings.defaultSettings() {
    return BreakSettings(
      workDuration: const Duration(minutes: 50),
      breakDuration: const Duration(minutes: 10),
      smartDetectionEnabled: false,
      twentyTwentyTwentyEnabled: false,
      workLocations: [],
      sensitivityLevel: 5,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'workDurationMinutes': workDuration.inMinutes,
      'breakDurationMinutes': breakDuration.inMinutes,
      'smartDetectionEnabled': smartDetectionEnabled,
      'twentyTwentyTwentyEnabled': twentyTwentyTwentyEnabled,
      'workLocations': workLocations.map((location) => location.toMap()).toList(),
      'sensitivityLevel': sensitivityLevel,
    };
  }

  factory BreakSettings.fromMap(Map<String, dynamic> map) {
    return BreakSettings(
      workDuration: Duration(minutes: map['workDurationMinutes'] as int),
      breakDuration: Duration(minutes: map['breakDurationMinutes'] as int),
      smartDetectionEnabled: map['smartDetectionEnabled'] as bool,
      twentyTwentyTwentyEnabled: map['twentyTwentyTwentyEnabled'] as bool,
      workLocations: (map['workLocations'] as List)
          .map((locationMap) => LocationPoint.fromMap(locationMap as Map<String, dynamic>))
          .toList(),
      sensitivityLevel: map['sensitivityLevel'] as int,
    );
  }
}
