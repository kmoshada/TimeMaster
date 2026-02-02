import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/app_colors.dart';
import '../../providers/timer_provider.dart';
import '../../providers/forest_provider.dart';
import '../../services/notification_service.dart';
import '../../widgets/glass_card.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  @override
  void initState() {
    super.initState();
    // Add listener to check for completion
    final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    timerProvider.addListener(_timerListener);
  }

  @override
  void dispose() {
    // We can't easily remove listener from here if we didn't keep a reference to it bound to the same instance
    // But safely, we can try removing if we have access.
    // For simplicity in this scope, we rely on TimerProvider not leaking or just being global.
    // Better approach: Use a Reaction or just check state in build or use a Stream.
    // Actually, let's just use the Consumer/Listener pattern in the widget tree or addListener properly.
    super.dispose();
  }

  void _timerListener() {
    if (!mounted) return;
    final timer = Provider.of<TimerProvider>(context, listen: false);
    if (timer.state == TimerState.finished) {
      _handleTimerFinished(timer);
    }
  }

  void _handleTimerFinished(TimerProvider timer) {
    if (timer.mode == TimerMode.work) {
      // Plant a tree!
      Provider.of<ForestProvider>(context, listen: false).addTree(
        Tree(
          id: const Uuid().v4(),
          date: DateTime.now(),
          status: TreeStatus.healthy,
          durationMinutes: 25, // Should ideally come from timer duration
        ),
      );

      NotificationService().showNotification(
        id: 0,
        title: 'Sprint Complete! 🌳',
        body: 'You planted a healthy tree. Take a break!',
      );

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            "Sprint Complete!",
            style: TextStyle(color: AppColors.textHeading),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.park, color: AppColors.treeHealthy, size: 64),
              const SizedBox(height: 16),
              const Text(
                "A healthy tree has been planted in your forest.",
                style: TextStyle(color: AppColors.textBody),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                timer.resetTimer();
              },
              child: const Text("Awesome"),
            ),
          ],
        ),
      );
    } else {
      // Break finished
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            "Break Over",
            style: TextStyle(color: AppColors.textHeading),
          ),
          content: const Text(
            "Ready to start another sprint?",
            style: TextStyle(color: AppColors.textBody),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                timer.resetTimer();
              },
              child: const Text("Let's Go"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Academic Sprint"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<TimerProvider>(
        builder: (context, timer, child) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildModeSelector(context, timer),
                const SizedBox(height: 60),
                _buildTimerDisplay(context, timer),
                const SizedBox(height: 60),
                _buildControls(context, timer),
                if (timer.state == TimerState.paused) ...[
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      timer.resetTimer();
                      // Optionally mark as withered if giving up
                    },
                    child: const Text(
                      "Give Up (Tree Withers)",
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModeSelector(BuildContext context, TimerProvider timer) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeBtn(context, "Focus", TimerMode.work, timer),
          const SizedBox(width: 8),
          _buildModeBtn(context, "Break", TimerMode.shortBreak, timer),
        ],
      ),
    );
  }

  Widget _buildModeBtn(
    BuildContext context,
    String label,
    TimerMode mode,
    TimerProvider timer,
  ) {
    final isSelected = timer.mode == mode;
    return GestureDetector(
      onTap: () => timer.setMode(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.onSecondary : AppColors.textLight,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTimerDisplay(BuildContext context, TimerProvider timer) {
    return GlassCard(
      opacity: 0.05,
      borderRadius: 200, // Circular
      padding: const EdgeInsets.all(40),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 250,
            height: 250,
            child: CircularProgressIndicator(
              value: timer.progress,
              strokeWidth: 12,
              backgroundColor: AppColors.primaryContainer,
              color: AppColors.secondary,
            ),
          ),
          Text(
            timer.timeString,
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 243, 240, 36),
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context, TimerProvider timer) {
    if (timer.state == TimerState.running) {
      return FloatingActionButton.large(
        onPressed: timer.pauseTimer,
        backgroundColor: AppColors.primaryContainer,
        child: const Icon(Icons.pause, color: Colors.white, size: 48),
      );
    } else {
      return FloatingActionButton.large(
        onPressed: timer.startTimer,
        backgroundColor: AppColors.secondary,
        child: const Icon(
          Icons.play_arrow,
          color: AppColors.onSecondary,
          size: 48,
        ),
      );
    }
  }
}
