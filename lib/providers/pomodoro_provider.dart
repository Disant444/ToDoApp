import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/config/app_config.dart';
import '../models/pomodoro_session.dart';

class PomodoroProvider with ChangeNotifier {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();
  
  List<PomodoroSession> _sessions = [];
  PomodoroSession? _currentSession;
  bool _isRunning = false;
  int _remainingSeconds = 25 * 60;
  PomodoroType _currentType = PomodoroType.work;
  
  // Configuración
  int _workDuration = 25;
  int _shortBreakDuration = 5;
  int _longBreakDuration = 15;
  int _sessionsBeforeLongBreak = 4;
  int _completedSessions = 0;

  List<PomodoroSession> get sessions => _sessions;
  PomodoroSession? get currentSession => _currentSession;
  bool get isRunning => _isRunning;
  int get remainingSeconds => _remainingSeconds;
  PomodoroType get currentType => _currentType;
  int get workDuration => _workDuration;
  int get shortBreakDuration => _shortBreakDuration;
  int get longBreakDuration => _longBreakDuration;
  int get sessionsBeforeLongBreak => _sessionsBeforeLongBreak;
  int get completedSessions => _completedSessions;

  PomodoroProvider() {
    loadSessions();
  }

  Future<void> loadSessions() async {
    if (AppConfig.useLocalTestMode) return;

    try {
      final snapshot = await _firestore
          .collection('pomodoro_sessions')
          .orderBy('startTime', descending: true)
          .limit(50)
          .get();

      _sessions = snapshot.docs
          .map((doc) => PomodoroSession.fromMap(doc.data()))
          .toList();
      notifyListeners();
    } catch (e) {
      print('Error loading sessions: $e');
    }
  }

  void startSession({String? taskId}) {
    _currentSession = PomodoroSession(
      id: _uuid.v4(),
      startTime: DateTime.now(),
      durationMinutes: _getCurrentDuration(),
      type: _currentType,
      taskId: taskId,
    );
    _isRunning = true;
    _remainingSeconds = _getCurrentDuration() * 60;
    notifyListeners();
    _startTimer();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isRunning) return false;
      
      _remainingSeconds--;
      
      if (_remainingSeconds <= 0) {
        await _completeSession();
        return false;
      }
      
      notifyListeners();
      return true;
    });
  }

  Future<void> _completeSession() async {
    if (_currentSession == null) return;

    _completedSessions++;
    _isRunning = false;
    
    final completedSession = _currentSession!.copyWith(
      endTime: DateTime.now(),
      isCompleted: true,
    );

    if (!AppConfig.useLocalTestMode) {
      await _firestore
          .collection('pomodoro_sessions')
          .doc(completedSession.id)
          .set(completedSession.toMap());
    }

    _sessions.insert(0, completedSession);
    _currentSession = null;
    
    // Cambiar al siguiente tipo de sesión
    _nextSessionType();
    
    notifyListeners();
  }

  void _nextSessionType() {
    if (_currentType == PomodoroType.work) {
      if (_completedSessions % _sessionsBeforeLongBreak == 0) {
        _currentType = PomodoroType.longBreak;
      } else {
        _currentType = PomodoroType.shortBreak;
      }
    } else {
      _currentType = PomodoroType.work;
    }
  }

  void pauseSession() {
    _isRunning = false;
    notifyListeners();
  }

  void resumeSession() {
    if (_currentSession != null) {
      _isRunning = true;
      notifyListeners();
      _startTimer();
    }
  }

  void cancelSession() {
    _isRunning = false;
    _currentSession = null;
    _remainingSeconds = _getCurrentDuration() * 60;
    notifyListeners();
  }

  void switchType(PomodoroType type) {
    _currentType = type;
    _remainingSeconds = _getCurrentDuration() * 60;
    notifyListeners();
  }

  int _getCurrentDuration() {
    switch (_currentType) {
      case PomodoroType.work:
        return _workDuration;
      case PomodoroType.shortBreak:
        return _shortBreakDuration;
      case PomodoroType.longBreak:
        return _longBreakDuration;
    }
  }

  void updateSettings({
    int? workDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    int? sessionsBeforeLongBreak,
  }) {
    _workDuration = workDuration ?? _workDuration;
    _shortBreakDuration = shortBreakDuration ?? _shortBreakDuration;
    _longBreakDuration = longBreakDuration ?? _longBreakDuration;
    _sessionsBeforeLongBreak = sessionsBeforeLongBreak ?? _sessionsBeforeLongBreak;
    notifyListeners();
  }

  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    final total = _getCurrentDuration() * 60;
    return (total - _remainingSeconds) / total;
  }
}
