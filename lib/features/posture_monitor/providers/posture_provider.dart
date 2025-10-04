import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PostureStatus {
  good,
  slouching,
  tooClose,
  unknown
}

class PostureProvider extends ChangeNotifier {
  CameraController? _cameraController;
  bool _isInitialized = false;
  bool _isMonitoring = false;
  bool _isProcessing = false;
  PostureStatus _currentStatus = PostureStatus.unknown;
  int _sensitivityLevel = 5; // 1-10 scale
  bool _hasPermission = false;
  bool _isCameraAvailable = false;

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isMonitoring => _isMonitoring;
  PostureStatus get currentStatus => _currentStatus;
  int get sensitivityLevel => _sensitivityLevel;
  bool get hasPermission => _hasPermission;
  bool get isCameraAvailable => _isCameraAvailable;
  CameraController? get cameraController => _cameraController;

  PostureProvider() {
    _loadSettings();

    // Only check camera permissions on supported platforms
    if (Platform.isAndroid || Platform.isIOS) {
      _checkPermissions();
    } else {
      // On platforms that handle camera permissions differently (like macOS)
      _hasPermission = true;
      notifyListeners();
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _sensitivityLevel = prefs.getInt('posture_sensitivity') ?? 5;
    notifyListeners();
  }

  Future<void> updateSensitivity(int level) async {
    if (level < 1 || level > 10) return;

    _sensitivityLevel = level;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('posture_sensitivity', level);
    notifyListeners();
  }

  Future<void> _checkPermissions() async {
    // Skip permission check on unsupported platforms
    if (!(Platform.isAndroid || Platform.isIOS)) {
      _hasPermission = false;
      return;
    }

    final cameraStatus = await Permission.camera.status;
    _hasPermission = cameraStatus.isGranted;
    notifyListeners();
  }

  Future<bool> requestCameraPermission() async {
    // Skip permission request on unsupported platforms
    if (!(Platform.isAndroid || Platform.isIOS)) {
      // For macOS, we can't use permission_handler's API
      // The camera access will be requested by the system when needed
      _hasPermission = true;
      notifyListeners();
      return true;
    }

    final status = await Permission.camera.request();
    _hasPermission = status.isGranted;
    notifyListeners();
    return _hasPermission;
  }

  Future<void> initializeCamera() async {
    // For macOS, we don't use permission_handler, the system will request permission
    // when we try to access the camera
    if (Platform.isAndroid || Platform.isIOS) {
      if (!_hasPermission) {
        _hasPermission = await requestCameraPermission();
        if (!_hasPermission) return;
      }
    }

    try {
      debugPrint('Attempting to get available cameras...');

      List<CameraDescription> cameras = [];
      try {
        cameras = await availableCameras();
        debugPrint('Found ${cameras.length} cameras');
        _isCameraAvailable = cameras.isNotEmpty;
      } catch (e) {
        debugPrint('Error getting available cameras: $e');
        _isCameraAvailable = false;
        _isInitialized = false;
        notifyListeners();

        // If we're on macOS and the camera isn't available, we'll use simulated data
        if (Platform.isMacOS) {
          debugPrint('Running on macOS, using simulated posture data');
          _isInitialized = true;
          notifyListeners();
          return;
        }
        return;
      }

      if (cameras.isEmpty) {
        debugPrint('No cameras found');
        _isCameraAvailable = false;
        _isInitialized = false;

        // If we're on macOS, we'll use simulated data
        if (Platform.isMacOS) {
          debugPrint('Running on macOS with no cameras, using simulated posture data');
          _isInitialized = true;
        }

        notifyListeners();
        return;
      }

      // Use front camera for posture detection if available
      CameraDescription selectedCamera;
      try {
        selectedCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        );
      } catch (e) {
        debugPrint('Error selecting camera: $e');

        if (cameras.isNotEmpty) {
          selectedCamera = cameras.first;
        } else {
          _isInitialized = false;
          notifyListeners();
          return;
        }
      }

      debugPrint('Selected camera: ${selectedCamera.name}');

      _cameraController = CameraController(
        selectedCamera,
        ResolutionPreset.low, // Lower resolution for better performance
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.yuv420
            : ImageFormatGroup.bgra8888,
      );

      debugPrint('Initializing camera controller...');
      await _cameraController?.initialize();
      debugPrint('Camera controller initialized successfully');

      _isInitialized = true;
      _isCameraAvailable = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      _isInitialized = Platform.isMacOS; // On macOS, still mark as initialized for simulation
      _isCameraAvailable = false;
      notifyListeners();
    }
  }

  Future<void> startPostureMonitoring() async {
    if (!_isInitialized || _isMonitoring) return;

    _isMonitoring = true;
    notifyListeners();

    // Start periodic posture detection
    _startPeriodicPostureDetection();
  }

  Future<void> stopPostureMonitoring() async {
    _isMonitoring = false;
    notifyListeners();
  }

  void _startPeriodicPostureDetection() async {
    if (!_isMonitoring) return;

    // Don't process images if already processing
    if (_isProcessing) {
      // Schedule next check
      Future.delayed(const Duration(seconds: 2), _startPeriodicPostureDetection);
      return;
    }

    try {
      _isProcessing = true;

      if (_isCameraAvailable && _cameraController != null && _cameraController!.value.isInitialized) {
        // Take picture using camera
        final image = await _cameraController!.takePicture();
        await _analyzePosture(image);
      } else {
        // Use simulated data when camera isn't available (like on macOS)
        await _simulatePostureAnalysis();
      }
    } catch (e) {
      debugPrint('Error in posture detection: $e');
      await _simulatePostureAnalysis();
    } finally {
      _isProcessing = false;

      // Schedule next check if still monitoring
      if (_isMonitoring) {
        Future.delayed(const Duration(seconds: 5), _startPeriodicPostureDetection);
      }
    }
  }

  Future<void> _simulatePostureAnalysis() async {
    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Simulated posture detection for platforms without camera support
    final random = DateTime.now().millisecondsSinceEpoch % 10;
    final adjustedThreshold = 10 - _sensitivityLevel;

    if (random < adjustedThreshold) {
      _currentStatus = PostureStatus.good;
    } else if (random < adjustedThreshold + 2) {
      _currentStatus = PostureStatus.slouching;
    } else {
      _currentStatus = PostureStatus.tooClose;
    }

    notifyListeners();
  }

  Future<void> _analyzePosture(XFile imageFile) async {
    // In a real implementation, this would use TFLite to analyze the image
    // For now, we'll simulate posture detection with random results

    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Get random status for demo purposes
    // In a real app, this would be the result of ML model inference
    final random = DateTime.now().millisecondsSinceEpoch % 10;

    // Adjust based on sensitivity
    // Higher sensitivity = more likely to detect issues
    final adjustedThreshold = 10 - _sensitivityLevel;

    if (random < adjustedThreshold) {
      _currentStatus = PostureStatus.good;
    } else if (random < adjustedThreshold + 2) {
      _currentStatus = PostureStatus.slouching;
    } else {
      _currentStatus = PostureStatus.tooClose;
    }

    // If bad posture detected, notify
    if (_currentStatus != PostureStatus.good) {
      // In a real app, this would trigger a notification
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }
}
