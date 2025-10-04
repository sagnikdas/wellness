import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise.dart';

class ExerciseService {
  List<Exercise> _exercises = [];
  final String _completionsBoxName = 'exercise_completions';

  Future<List<Exercise>> loadExercises() async {
    if (_exercises.isNotEmpty) {
      return _exercises;
    }

    try {
      // Load exercise data from JSON asset
      final jsonString = await rootBundle.loadString('assets/exercises/exercises.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      _exercises = jsonList.map((json) => Exercise.fromJson(json)).toList();
      return _exercises;
    } catch (e) {
      debugPrint('Error loading exercises: $e');

      // Return sample exercises if loading fails
      return _getSampleExercises();
    }
  }

  Future<List<Exercise>> getExercisesByBodyPart(BodyPart part) async {
    final exercises = await loadExercises();

    return exercises.where((exercise) =>
      exercise.targetAreas.contains(part) ||
      exercise.targetAreas.contains(BodyPart.fullBody)
    ).toList();
  }

  Future<List<Exercise>> getRecommendedExercises({int limit = 3}) async {
    final exercises = await loadExercises();
    final completions = await getCompletionHistory();

    // Sort by least recently completed
    exercises.sort((a, b) {
      final lastCompletionA = _getLastCompletionDate(a.id, completions);
      final lastCompletionB = _getLastCompletionDate(b.id, completions);

      if (lastCompletionA == null && lastCompletionB == null) {
        return 0;
      } else if (lastCompletionA == null) {
        return -1; // A should come first (never completed)
      } else if (lastCompletionB == null) {
        return 1; // B should come first (never completed)
      }

      return lastCompletionA.compareTo(lastCompletionB);
    });

    // Return the top exercises
    return exercises.take(limit).toList();
  }

  Future<void> recordExerciseCompletion(String exerciseId, Duration duration) async {
    final box = await Hive.openBox<String>(_completionsBoxName);

    final completion = ExerciseCompletion(
      exerciseId: exerciseId,
      completedAt: DateTime.now(),
      duration: duration,
    );

    // Store as JSON string
    final jsonCompletion = json.encode(completion.toJson());

    // Generate a key with timestamp for sorting
    final key = '${DateTime.now().millisecondsSinceEpoch}_$exerciseId';

    await box.put(key, jsonCompletion);
  }

  Future<List<ExerciseCompletion>> getCompletionHistory() async {
    final box = await Hive.openBox<String>(_completionsBoxName);

    final completions = <ExerciseCompletion>[];

    for (var key in box.keys) {
      try {
        final jsonString = box.get(key);
        if (jsonString != null) {
          final Map<String, dynamic> jsonMap = json.decode(jsonString);
          final completion = ExerciseCompletion.fromJson(jsonMap);
          completions.add(completion);
        }
      } catch (e) {
        debugPrint('Error parsing completion data: $e');
      }
    }

    // Sort by most recent first
    completions.sort((a, b) => b.completedAt.compareTo(a.completedAt));

    return completions;
  }

  Future<List<ExerciseCompletion>> getCompletionsForDate(DateTime date) async {
    final allCompletions = await getCompletionHistory();

    // Filter completions for the specified date
    return allCompletions.where((completion) {
      final completionDate = completion.completedAt;
      return completionDate.year == date.year &&
             completionDate.month == date.month &&
             completionDate.day == date.day;
    }).toList();
  }

  Future<List<ExerciseCompletion>> getCompletionsForExercise(String exerciseId) async {
    final allCompletions = await getCompletionHistory();

    // Filter completions for the specified exercise
    return allCompletions.where((completion) =>
      completion.exerciseId == exerciseId
    ).toList();
  }

  // Helper function to find the last completion date for an exercise
  DateTime? _getLastCompletionDate(String exerciseId, List<ExerciseCompletion> completions) {
    final exerciseCompletions = completions
        .where((completion) => completion.exerciseId == exerciseId)
        .toList();

    if (exerciseCompletions.isEmpty) {
      return null;
    }

    // Find the most recent completion
    return exerciseCompletions.fold(
      exerciseCompletions.first.completedAt,
      (DateTime? latest, completion) =>
          latest!.isAfter(completion.completedAt) ? latest : completion.completedAt
    );
  }

  // Sample exercises for testing or fallback
  List<Exercise> _getSampleExercises() {
    return [
      Exercise(
        id: 'neck_stretch',
        title: 'Neck Stretch',
        description: 'Gentle stretch for neck muscles to relieve tension.',
        steps: [
          'Sit upright with shoulders relaxed.',
          'Slowly tilt your head toward your right shoulder.',
          'Hold for 15-30 seconds, feeling the stretch on the left side of your neck.',
          'Return to center and repeat on the opposite side.'
        ],
        imageAsset: 'assets/exercises/neck_stretch.png',
        targetAreas: [BodyPart.neck],
        recommendedDuration: const Duration(seconds: 60),
      ),
      Exercise(
        id: 'wrist_flexor_stretch',
        title: 'Wrist Flexor Stretch',
        description: 'Stretch for the inner wrists to prevent carpal tunnel.',
        steps: [
          'Extend your arm forward with palm facing up.',
          'Gently pull fingers back with other hand.',
          'Hold for 15-30 seconds.',
          'Switch arms and repeat.'
        ],
        imageAsset: 'assets/exercises/wrist_stretch.png',
        targetAreas: [BodyPart.wrists, BodyPart.arms],
        recommendedDuration: const Duration(seconds: 45),
      ),
      Exercise(
        id: 'shoulder_rolls',
        title: 'Shoulder Rolls',
        description: 'Simple exercise to relieve shoulder tension.',
        steps: [
          'Sit or stand with back straight.',
          'Roll shoulders forward in circular motion 10 times.',
          'Reverse direction and roll backward 10 times.'
        ],
        imageAsset: 'assets/exercises/shoulder_rolls.png',
        targetAreas: [BodyPart.shoulders],
        recommendedDuration: const Duration(seconds: 30),
      ),
      Exercise(
        id: 'eye_palming',
        title: 'Eye Palming',
        description: 'Relaxing technique to rest tired eyes.',
        steps: [
          'Rub your palms together to generate warmth.',
          'Close your eyes and place your warm palms over your eye sockets.',
          'Relax and breathe deeply for 30-60 seconds.',
          'Slowly remove hands and open eyes.'
        ],
        imageAsset: 'assets/exercises/eye_palming.png',
        targetAreas: [BodyPart.eyes],
        recommendedDuration: const Duration(seconds: 60),
      ),
      Exercise(
        id: 'desk_pushup',
        title: 'Desk Push-ups',
        description: 'Modified push-ups using your desk to strengthen arms and chest.',
        steps: [
          'Stand facing desk with feet shoulder-width apart.',
          'Place hands on desk edge, slightly wider than shoulders.',
          'Lower chest toward desk by bending elbows.',
          'Push back to starting position.',
          'Repeat 10-15 times.'
        ],
        imageAsset: 'assets/exercises/desk_pushup.png',
        targetAreas: [BodyPart.arms, BodyPart.shoulders],
        recommendedDuration: const Duration(seconds: 90),
      ),
    ];
  }
}
