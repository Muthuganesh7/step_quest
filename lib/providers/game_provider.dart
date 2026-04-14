import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/game_models.dart';
import '../services/storage_service.dart';
import '../services/pedometer_service.dart';

class GameProvider extends ChangeNotifier {
  late GameState _state;
  late StorageService _storage;
  final PedometerService _pedometer = PedometerService();
  final Random _random = Random();
  final Uuid _uuid = const Uuid();

  bool _isLoaded = false;
  bool _isPlaying = false;

  // Visual game state - STEP-BASED MOVEMENT
  double _pathOffset = 0.0; // advances by 0.02 per step, not continuous
  double _currentSpeed = 0.0; // animation speed for smooth transitions
  List<CollectibleItem> _collectibles = [];
  List<CollectibleItem> _floatingScores = [];
  String? _lastCollectedEmoji;
  Environment? _transitionEnv;
  bool _showEnvTransition = false;

  StreamSubscription? _stepSub;
  Timer? _gameLoop;

  // Step-based animation control
  double _stepAnimProgress = 0.0; // 0..1 for smooth animation per step
  bool _isAnimatingStep = false;
  int _stepCounter = 0; // Count consecutive steps for spawning logic

  // Getters
  GameState get state => _state;
  bool get isLoaded => _isLoaded;
  bool get isPlaying => _isPlaying;
  double get pathOffset => _pathOffset;
  double get currentSpeed => _currentSpeed;
  List<CollectibleItem> get collectibles => _collectibles;
  String? get lastCollectedEmoji => _lastCollectedEmoji;
  bool get showEnvTransition => _showEnvTransition;
  Environment? get transitionEnv => _transitionEnv;

  // Step burst for visual feedback
  int _stepBurst = 0;
  int get stepBurst => _stepBurst;

  Future<void> init() async {
    _storage = await StorageService.getInstance();
    _state = await _storage.loadGameState();
    await _storage.updateStreak(_state);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> startGame({bool simulate = false}) async {
    if (_isPlaying) return;
    _isPlaying = true;
    _currentSpeed = 0;
    _stepAnimProgress = 0;
    _stepCounter = 0;

    // Listen for steps
    await _pedometer.start(simulate: simulate);
    _stepSub = _pedometer.onStep.listen(_onStep);

    // Game loop: 60fps for smooth animations
    _gameLoop = Timer.periodic(const Duration(milliseconds: 16), _tick);

    notifyListeners();
  }

  void stopGame() {
    _isPlaying = false;
    _pedometer.stop();
    _stepSub?.cancel();
    _gameLoop?.cancel();
    _storage.saveGameState(_state);
    notifyListeners();
  }

  void _onStep(int _) {
    if (!_isPlaying) return;

    _state.totalSteps++;
    _state.todaySteps++;
    _stepCounter++;
    _stepBurst = (_stepBurst + 1) % 1000;

    // Queue the path animation for this step
    _stepAnimProgress = 0.0;
    _isAnimatingStep = true;

    // ⭐ SPAWN COLLECTIBLE EVERY 8-12 STEPS (not on timer!)
    if (_stepCounter % (8 + _random.nextInt(5)) == 0) {
      _spawnCollectible();
    }

    // Check environment transition
    final newEnv = _state.getEnvironmentForSteps(_state.totalSteps);
    if (newEnv != _state.currentEnvironment) {
      _triggerEnvTransition(newEnv);
      _state.currentEnvironment = newEnv;
    }

    // Auto-save every 50 steps
    if (_state.totalSteps % 50 == 0) {
      _storage.saveGameState(_state);
    }

    notifyListeners();
  }

  void _tick(Timer t) {
    if (!_isPlaying) return;

    // Smooth animation for step movement (each step animates over ~100ms)
    if (_isAnimatingStep) {
      _stepAnimProgress += 0.16 / 100.0; // 16ms per frame / 100ms total animation
      if (_stepAnimProgress >= 1.0) {
        _stepAnimProgress = 1.0;
        _isAnimatingStep = false;
        // Add path offset for completed step
        _pathOffset = (_pathOffset + 0.02) % 1.0;
      }
      _currentSpeed = _stepAnimProgress * 0.02; // Animate speed based on progress
    } else {
      _currentSpeed = 0.0;
    }

    // Move collectibles closer with each step's animation
    for (final item in _collectibles) {
      if (!item.collected) {
        item.pathY = (item.pathY + _currentSpeed * 2.5).clamp(0.0, 1.1);
      }
    }

    // Remove items that passed
    _collectibles.removeWhere((item) => item.pathY > 1.05 || item.collected && item.pathY > 0.9);

    notifyListeners();
  }

  void _spawnCollectible() {
    final env = kEnvironments[_state.currentEnvironment]!;
    final collectibleList = env.collectibles;
    final emoji = collectibleList[_random.nextInt(collectibleList.length)];

    int points;
    switch (emoji) {
      case '💎': points = 50; break;
      case '⭐': points = 30; break;
      case '🏆': points = 100; break;
      default: points = 10;
    }

    final item = CollectibleItem(
      id: _uuid.v4(),
      emoji: emoji,
      points: points,
      laneX: 0.2 + _random.nextDouble() * 0.6, // 20%-80% width
      pathY: 0.0,
    );

    _collectibles.add(item);
  }

  void collectItem(CollectibleItem item) {
    if (item.collected) return;
    item.collected = true;
    _state.score += item.points;
    _state.totalItemsCollected++;
    _lastCollectedEmoji = item.emoji;
    _storage.saveGameState(_state);
    Future.delayed(const Duration(milliseconds: 800), () {
      _lastCollectedEmoji = null;
      notifyListeners();
    });
    notifyListeners();
  }

  void _triggerEnvTransition(Environment env) {
    _transitionEnv = env;
    _showEnvTransition = true;
    Future.delayed(const Duration(seconds: 3), () {
      _showEnvTransition = false;
      notifyListeners();
    });
  }

  void setSimulationSpeed(String speed) {
    _pedometer.setSimulationSpeed(speed);
  }

  @override
  void dispose() {
    stopGame();
    _pedometer.dispose();
    super.dispose();
  }
}
