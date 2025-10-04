enum BodyPart {
  neck,
  shoulders,
  back,
  arms,
  wrists,
  legs,
  eyes,
  fullBody
}

class Exercise {
  final String id;
  final String title;
  final String description;
  final List<String> steps;
  final String imageAsset;
  final List<BodyPart> targetAreas;
  final Duration recommendedDuration;
  final bool requiresStanding;

  Exercise({
    required this.id,
    required this.title,
    required this.description,
    required this.steps,
    required this.imageAsset,
    required this.targetAreas,
    required this.recommendedDuration,
    this.requiresStanding = false,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      steps: List<String>.from(json['steps']),
      imageAsset: json['imageAsset'],
      targetAreas: (json['targetAreas'] as List)
          .map((area) => BodyPart.values.firstWhere(
                (e) => e.toString() == 'BodyPart.${area}',
                orElse: () => BodyPart.fullBody,
              ))
          .toList(),
      recommendedDuration: Duration(seconds: json['durationSeconds'] ?? 60),
      requiresStanding: json['requiresStanding'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'steps': steps,
      'imageAsset': imageAsset,
      'targetAreas': targetAreas
          .map((area) => area.toString().split('.').last)
          .toList(),
      'durationSeconds': recommendedDuration.inSeconds,
      'requiresStanding': requiresStanding,
    };
  }
}

class ExerciseCompletion {
  final String exerciseId;
  final DateTime completedAt;
  final Duration duration;

  ExerciseCompletion({
    required this.exerciseId,
    required this.completedAt,
    required this.duration,
  });

  factory ExerciseCompletion.fromJson(Map<String, dynamic> json) {
    return ExerciseCompletion(
      exerciseId: json['exerciseId'],
      completedAt: DateTime.fromMillisecondsSinceEpoch(json['completedAt']),
      duration: Duration(seconds: json['durationSeconds']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'completedAt': completedAt.millisecondsSinceEpoch,
      'durationSeconds': duration.inSeconds,
    };
  }
}
