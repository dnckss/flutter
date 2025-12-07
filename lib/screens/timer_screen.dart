import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../models/timer_session.dart';
import '../providers/timer_providers.dart';
import '../services/notification_service.dart';

/// 타이머 화면
class TimerScreen extends ConsumerStatefulWidget {
  final String? planId;

  const TimerScreen({super.key, this.planId});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  Timer? _timer;
  int _remainingSeconds = AppConstants.defaultFocusDuration * 60;
  TimerMode _currentMode = TimerMode.focus;
  bool _isRunning = false;
  int _sessionCount = 0;
  DateTime? _sessionStartTime;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _sessionStartTime = DateTime.now();
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _onTimerComplete();
        }
      });
    });
  }

  void _pauseTimer() {
    setState(() {
      _isRunning = false;
    });
    _timer?.cancel();
  }

  void _resetTimer() {
    setState(() {
      _isRunning = false;
      _remainingSeconds = _getDurationForMode(_currentMode) * 60;
    });
    _timer?.cancel();
  }

  void _switchMode() {
    setState(() {
      _isRunning = false;
      _currentMode = _currentMode == TimerMode.focus
          ? TimerMode.rest
          : TimerMode.focus;
      _remainingSeconds = _getDurationForMode(_currentMode) * 60;
    });
    _timer?.cancel();
  }

  int _getDurationForMode(TimerMode mode) {
    if (mode == TimerMode.focus) {
      return AppConstants.defaultFocusDuration;
    } else {
      // 긴 휴식인지 확인
      if (_sessionCount % AppConstants.sessionsUntilLongBreak == 0 &&
          _sessionCount > 0) {
        return AppConstants.longBreakDuration;
      }
      return AppConstants.defaultBreakDuration;
    }
  }

  Future<void> _onTimerComplete() async {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });

    // 세션 저장
    if (_sessionStartTime != null) {
      final session = TimerSession(
        id: const Uuid().v4(),
        startTime: _sessionStartTime!,
        endTime: DateTime.now(),
        mode: _currentMode,
        planId: widget.planId,
      );

      try {
        final notifier = ref.read(timerSessionNotifierProvider.notifier);
        await notifier.createSession(session);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('세션 저장 실패: $e')),
          );
        }
      }
    }

    // 알림 표시
    await NotificationService.instance.showTimerEndNotification();
    
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_currentMode == TimerMode.focus ? '집중 시간 완료!' : '휴식 완료!'),
          content: Text(
            _currentMode == TimerMode.focus
                ? '잠시 휴식을 취하세요.'
                : '다음 집중 시간을 시작하세요.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _switchMode();
              },
              child: const Text('다음'),
            ),
          ],
        ),
      );
    }

    if (_currentMode == TimerMode.focus) {
      setState(() {
        _sessionCount++;
      });
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('집중 타이머'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 모드 표시
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: _currentMode == TimerMode.focus
                    ? Colors.blue.withValues(alpha: 0.1)
                    : Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _currentMode == TimerMode.focus ? '집중 시간' : '휴식 시간',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _currentMode == TimerMode.focus
                      ? Colors.blue
                      : Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 48),
            // 타이머 표시
            Text(
              _formatTime(_remainingSeconds),
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 48),
            // 컨트롤 버튼
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isRunning)
                  ElevatedButton.icon(
                    onPressed: _startTimer,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('시작'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: _pauseTimer,
                    icon: const Icon(Icons.pause),
                    label: const Text('일시정지'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh),
                  label: const Text('리셋'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // 모드 전환 버튼
            TextButton(
              onPressed: _switchMode,
              child: Text(
                _currentMode == TimerMode.focus
                    ? '휴식 모드로 전환'
                    : '집중 모드로 전환',
              ),
            ),
            const SizedBox(height: 16),
            // 세션 카운트
            Text(
              '완료한 집중 세션: $_sessionCount',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

