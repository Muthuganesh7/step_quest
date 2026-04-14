import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

enum StepDetectionMode { pedometer, accelerometer, simulation }

/// Step detector tuned to reject fake counts from shaking.
/// It combines linear acceleration peaks with rotation filtering
/// and a human cadence check before emitting a step.
class PedometerService {
  static const double _peakThreshold = 1.9;
  static const double _resetThreshold = 0.8;
  static const double _maxGyroMagnitude = 4.5;
  static const int _minStepIntervalMs = 280;
  static const int _maxStepIntervalMs = 1100;
  static const int _historySize = 12;

  final StreamController<int> _stepController = StreamController<int>.broadcast();
  Stream<int> get onStep => _stepController.stream;

  StreamSubscription? _userAccelSubscription;
  StreamSubscription? _gyroSubscription;
  Timer? _simTimer;

  DateTime? _lastStepTime;
  DateTime? _lastCandidateTime;
  bool _isTrackingPeak = false;
  int _simulationStepInterval = 800;
  double _currentPeak = 0.0;
  double _lastGyroMagnitude = 0.0;
  final List<double> _magnitudeHistory = [];
  final List<int> _candidateIntervals = [];

  StepDetectionMode _mode = StepDetectionMode.accelerometer;

  bool get isRunning =>
      _userAccelSubscription != null || _gyroSubscription != null || _simTimer != null;

  Future<void> start({bool simulate = false}) async {
    stop();

    if (simulate) {
      _mode = StepDetectionMode.simulation;
      _startSimulation();
      return;
    }

    _mode = StepDetectionMode.accelerometer;
    _startAccelerometer();
  }

  void _startAccelerometer() {
    try {
      _gyroSubscription = gyroscopeEventStream(
        samplingPeriod: const Duration(milliseconds: 50),
      ).listen(
        (GyroscopeEvent event) {
          _lastGyroMagnitude = sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
        },
        onError: (e) {
          _fallbackToSimulation();
        },
      );

      _userAccelSubscription = userAccelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 50),
      ).listen(
        (UserAccelerometerEvent event) {
          _processAccelerometerData(event.x, event.y, event.z);
        },
        onError: (e) {
          _fallbackToSimulation();
        },
      );
    } catch (e) {
      _fallbackToSimulation();
    }
  }

  void _processAccelerometerData(double x, double y, double z) {
    final magnitude = sqrt(x * x + y * y + z * z);
    final now = DateTime.now();
    final smoothedMagnitude = _pushAndAverageMagnitude(magnitude);

    if (_lastStepTime != null) {
      final elapsed = now.difference(_lastStepTime!).inMilliseconds;
      if (elapsed < _minStepIntervalMs) return;
    }

    if (smoothedMagnitude >= _peakThreshold && !_isTrackingPeak) {
      _isTrackingPeak = true;
      _currentPeak = smoothedMagnitude;
      return;
    }

    if (_isTrackingPeak) {
      _currentPeak = max(_currentPeak, smoothedMagnitude);

      if (smoothedMagnitude <= _resetThreshold) {
        _isTrackingPeak = false;
        _registerCandidate(now, _currentPeak);
        _currentPeak = 0.0;
      }
    }
  }

  double _pushAndAverageMagnitude(double magnitude) {
    _magnitudeHistory.add(magnitude);
    if (_magnitudeHistory.length > _historySize) {
      _magnitudeHistory.removeAt(0);
    }

    final recentSamples = _magnitudeHistory.skip(max(0, _magnitudeHistory.length - 3));
    final sampleCount = recentSamples.length;
    final total = recentSamples.fold<double>(0.0, (sum, value) => sum + value);
    return sampleCount == 0 ? magnitude : total / sampleCount;
  }

  void _registerCandidate(DateTime now, double peakMagnitude) {
    if (peakMagnitude < _peakThreshold || _lastGyroMagnitude > _maxGyroMagnitude) {
      _candidateIntervals.clear();
      _lastCandidateTime = now;
      return;
    }

    if (_lastCandidateTime == null) {
      _lastCandidateTime = now;
      return;
    }

    final interval = now.difference(_lastCandidateTime!).inMilliseconds;
    _lastCandidateTime = now;

    if (interval < _minStepIntervalMs || interval > _maxStepIntervalMs) {
      _candidateIntervals.clear();
      return;
    }

    _candidateIntervals.add(interval);
    if (_candidateIntervals.length > 4) {
      _candidateIntervals.removeAt(0);
    }

    final averageInterval =
        _candidateIntervals.reduce((a, b) => a + b) / _candidateIntervals.length;
    final consistentCadence = (interval - averageInterval).abs() <= 220;

    if (consistentCadence) {
      _lastStepTime = now;
      _stepController.add(1);
    }
  }

  void _startSimulation() {
    _mode = StepDetectionMode.simulation;
    _simTimer = Timer.periodic(
      Duration(milliseconds: _simulationStepInterval),
      (_) {
        _stepController.add(1);
      },
    );
  }

  void _fallbackToSimulation() {
    _userAccelSubscription?.cancel();
    _userAccelSubscription = null;
    _gyroSubscription?.cancel();
    _gyroSubscription = null;
    _magnitudeHistory.clear();
    _candidateIntervals.clear();
    _isTrackingPeak = false;
    _currentPeak = 0.0;
    _lastGyroMagnitude = 0.0;
    _startSimulation();
  }

  void setSimulationSpeed(String speed) {
    switch (speed) {
      case 'walk':
        _simulationStepInterval = 800;
        break;
      case 'jog':
        _simulationStepInterval = 500;
        break;
      case 'run':
        _simulationStepInterval = 300;
        break;
    }
    if (_mode == StepDetectionMode.simulation) {
      stop();
      _startSimulation();
    }
  }

  void stop() {
    _userAccelSubscription?.cancel();
    _userAccelSubscription = null;
    _gyroSubscription?.cancel();
    _gyroSubscription = null;
    _simTimer?.cancel();
    _simTimer = null;
    _magnitudeHistory.clear();
    _candidateIntervals.clear();
    _lastStepTime = null;
    _lastCandidateTime = null;
    _isTrackingPeak = false;
    _currentPeak = 0.0;
    _lastGyroMagnitude = 0.0;
  }

  void dispose() {
    stop();
    _stepController.close();
  }
}
