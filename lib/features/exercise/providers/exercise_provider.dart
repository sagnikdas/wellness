import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/exercise.dart';
import '../services/exercise_service.dart';

class ExerciseProvider extends ChangeNotifier {
  final ExerciseService _service = ExerciseService();

  List<Exercise> _allExercises = [];
  List<Exercise> _filteredExercises = [];
  List<ExerciseCompletion> _completionHistory = [];
  List<Exercise> _recommendedExercises = [];

  bool _isLoading = true;
  BodyPart? _selectedFilter;
  bool _onlySittingExercises = false;

  // Step counting
  int _steps = 0;
  Stream<StepCount>? _stepCountStream;
  bool _hasStepCountPermission = false;

  // Timer state for exercises
  bool _isExerciseActive = false;
  Exercise? _currentExercise;
  Duration _remainingTime = Duration.zero;
  Timer? _exerciseTimer;

  // Getters
  List<Exercise> get exercises => _filteredExercises;
  List<Exercise> get allExercises => _allExercises;
  List<Exercise> get recommendedExercises => _recommendedExercises;
  List<ExerciseCompletion> get completions => _completionHistory;
  bool get isLoading => _isLoading;
  BodyPart? get selectedFilter => _selectedFilter;
  bool get onlySittingExercises => _onlySittingExercises;

  int get steps => _steps;
  bool get hasStepCountPermission => _hasStepCountPermission;

  bool get isExerciseActive => _isExerciseActive;
  Exercise? get currentExercise => _currentExercise;
  Duration get remainingTime => _remainingTime;

  ExerciseProvider() {
    _init();
  }

  Future<void> _init() async {
    await _loadExercises();
    await _loadCompletions();
    await _loadRecommendedExercises();

    // Only check step count permission on Android and iOS
    if (Platform.isAndroid || Platform.isIOS) {
      await _checkStepCountPermission();
    } else {
      // On platforms like macOS where step count is not supported
      _hasStepCountPermission = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadExercises() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allExercises = await _service.loadExercises();
      _applyFilters();
    } catch (e) {
      debugPrint('Error loading exercises: $e');
    }
  }

  Future<void> _loadCompletions() async {
    try {
      _completionHistory = await _service.getCompletionHistory();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading completion history: $e');
    }
  }

  Future<void> _loadRecommendedExercises() async {
    try {
      _recommendedExercises = await _service.getRecommendedExercises();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading recommended exercises: $e');
    }
  }

  void _applyFilters() {
    _filteredExercises = _allExercises.where((exercise) {
      // Apply body part filter if selected
      if (_selectedFilter != null &&
          !exercise.targetAreas.contains(_selectedFilter) &&
          !exercise.targetAreas.contains(BodyPart.fullBody)) {
        return false;
      }

      // Filter out standing exercises if sitting only
      if (_onlySittingExercises && exercise.requiresStanding) {
        return false;
      }

      return true;
    }).toList();

    notifyListeners();
  }

  void setBodyPartFilter(BodyPart? part) {
    _selectedFilter = part;
    _applyFilters();
  }

  void setSittingOnlyFilter(bool sittingOnly) {
    _onlySittingExercises = sittingOnly;
    _applyFilters();
  }

  Future<void> recordExerciseCompletion(String exerciseId, Duration duration) async {
    await _service.recordExerciseCompletion(exerciseId, duration);

    // Reload completions and recommendations
    await _loadCompletions();
    await _loadRecommendedExercises();
  }

  Future<void> startExercise(Exercise exercise) async {
    if (_isExerciseActive) {
      await stopExercise(completed: false);
    }

    _currentExercise = exercise;
    _remainingTime = exercise.recommendedDuration;
    _isExerciseActive = true;

    // Start timer that ticks every second
    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        _remainingTime = Duration(seconds: _remainingTime.inSeconds - 1);
        notifyListeners();
      } else {
        // Exercise completed
        stopExercise(completed: true);
      }
    });

    notifyListeners();
  }

  Future<void> stopExercise({required bool completed}) async {
    _exerciseTimer?.cancel();
    _exerciseTimer = null;

    // Record completion if the exercise was finished
    if (completed && _currentExercise != null) {
      final duration = _currentExercise!.recommendedDuration - _remainingTime;
      await recordExerciseCompletion(_currentExercise!.id, duration);
    }

    _currentExercise = null;
    _remainingTime = Duration.zero;
    _isExerciseActive = false;

    notifyListeners();
  }

  Future<void> pauseExercise() async {
    _exerciseTimer?.cancel();
    notifyListeners();
  }

  Future<void> resumeExercise() async {
    if (_currentExercise != null && _remainingTime.inSeconds > 0) {
      _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingTime.inSeconds > 0) {
          _remainingTime = Duration(seconds: _remainingTime.inSeconds - 1);
          notifyListeners();
        } else {
          // Exercise completed
          stopExercise(completed: true);
        }
      });

      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await _loadExercises();
    await _loadCompletions();
    await _loadRecommendedExercises();
  }

  Future<void> _checkStepCountPermission() async {
    // Skip permission check on unsupported platforms
    if (!(Platform.isAndroid || Platform.isIOS)) {
      _hasStepCountPermission = false;
      return;
    }

    if (await Permission.activityRecognition.isGranted) {
      _hasStepCountPermission = true;
      _initStepCounter();
    } else {
      _hasStepCountPermission = false;
    }
    notifyListeners();
  }

  Future<bool> requestStepCountPermission() async {
    // Skip permission request on unsupported platforms
    if (!(Platform.isAndroid || Platform.isIOS)) {
      _hasStepCountPermission = false;
      return false;
    }

    final status = await Permission.activityRecognition.request();
    _hasStepCountPermission = status.isGranted;

    if (_hasStepCountPermission) {
      _initStepCounter();
    }

    notifyListeners();
    return _hasStepCountPermission;
  }

  void _initStepCounter() {
    // Only initialize step counter on supported platforms
    if (!(Platform.isAndroid || Platform.isIOS)) {
      return;
    }

    try {
      _stepCountStream = Pedometer.stepCountStream;

      _stepCountStream?.listen((StepCount event) {
        _steps = event.steps;
        notifyListeners();
      }).onError((error) {
        debugPrint("Step count error: $error");
      });
    } catch (e) {
      debugPrint('Error initializing step counter: $e');
    }
  }

  @override
  void dispose() {
    _exerciseTimer?.cancel();
    super.dispose();
  }
}
