import 'dart:async';
import 'package:flutter/foundation.dart';

enum TimerState { initial, running, paused, finished }

enum TimerMode { work, shortBreak }

class TimerProvider with ChangeNotifier {
  Timer? _timer;
  int _duration = 25 * 60; // 25 minutes default
  int _remainingTime = 25 * 60;
  TimerState _state = TimerState.initial;
  TimerMode _mode = TimerMode.work;

  // Getters
  int get remainingTime => _remainingTime;
  TimerState get state => _state;
  TimerMode get mode => _mode;
  int get currentDuration => _duration;
  double get progress => _remainingTime / _duration;

  void startTimer() {
    if (_state == TimerState.running) return;
    _state = TimerState.running;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        _remainingTime--;
        notifyListeners();
      } else {
        _finishTimer();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _state = TimerState.paused;
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _state = TimerState.initial;
    _remainingTime = _duration;
    notifyListeners();
  }

  void setMode(TimerMode mode) {
    _mode = mode;
    _duration = mode == TimerMode.work ? 25 * 60 : 5 * 60;
    resetTimer(); // Also notifies
  }

  void _finishTimer() {
    _timer?.cancel();
    _state = TimerState.finished;
    notifyListeners();
  }

  String get timeString {
    final minutes = (_remainingTime / 60).floor();
    final seconds = _remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
