import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/break_reminder/providers/break_reminder_provider.dart';
import '../../features/water_tracker/providers/water_tracking_provider.dart';
import '../../features/posture_monitor/providers/posture_provider.dart';
import '../../features/exercise/providers/exercise_provider.dart';
import '../../features/analytics/providers/analytics_provider.dart';
import '../widgets/wellness_card.dart';
import './timer_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wellness Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshData(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refreshData(context),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWellnessScore(),
                _buildBreakReminderCard(),
                _buildWaterTrackerCard(),
                _buildPostureMonitorCard(),
                _buildExercisesCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWellnessScore() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, _) {
        final score = provider.todayScore;
        final isLoading = provider.isLoading;

        return WellnessCard(
          title: 'Today\'s Wellness Score',
          isLoading: isLoading,
          onTap: () {
            // Navigate to analytics detail screen
          },
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      score != null ? '${score.overallScore.round()}' : '--',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildScoreIndicator('Breaks', score?.breakScore ?? 0, Colors.blueAccent),
                  _buildScoreIndicator('Water', score?.waterScore ?? 0, Colors.cyan),
                  _buildScoreIndicator('Exercise', score?.exerciseScore ?? 0, Colors.orange),
                  _buildScoreIndicator('Posture', score?.postureScore ?? 0, Colors.purple),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScoreIndicator(String label, double score, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: score / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeWidth: 8,
            ),
            Text(
              score.round().toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBreakReminderCard() {
    return Consumer<BreakReminderProvider>(
      builder: (context, provider, _) {
        final isActive = provider.isActive;
        final isOnBreak = provider.isOnBreak;
        final remainingTime = isOnBreak
            ? provider.remainingBreakTime
            : provider.remainingWorkTime;

        String statusText = '';
        if (isActive) {
          statusText = isOnBreak
              ? 'Break time! Relax.'
              : 'Working session in progress';
        } else {
          statusText = 'Break timer is inactive';
        }

        return WellnessCard(
          title: 'Break Reminder',
          onTap: () {
            // Navigate to break reminder detail screen
          },
          trailing: Switch(
            value: isActive,
            onChanged: (value) {
              if (value) {
                provider.startBreakReminder();
              } else {
                provider.stopBreakReminder();
              }
            },
          ),
          child: Column(
            children: [
              Text(statusText,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              if (isActive) ...[
                TimerWidget(
                  duration: remainingTime,
                  progress: isOnBreak
                      ? provider.breakProgress
                      : provider.workProgress,
                  color: isOnBreak
                      ? Colors.green
                      : Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (provider.isActive && !provider.isOnBreak)
                      ElevatedButton(
                        onPressed: () => provider.skipToBreak(),
                        child: const Text('Take Break Now'),
                      ),
                    if (provider.isOnBreak)
                      ElevatedButton(
                        onPressed: () => provider.skipBreak(),
                        child: const Text('End Break'),
                      ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => provider.startBreakReminder(),
                  child: const Text('Start Timer'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildWaterTrackerCard() {
    return Consumer<WaterTrackingProvider>(
      builder: (context, provider, _) {
        final percentage = provider.percentage;
        final currentAmount = provider.currentAmount;
        final targetAmount = provider.targetAmount;
        final isLoading = provider.isLoading;

        return WellnessCard(
          title: 'Water Intake',
          isLoading: isLoading,
          onTap: () {
            // Navigate to water tracker detail screen
          },
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$currentAmount / $targetAmount ml',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 20,
                  backgroundColor: Colors.blue.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: _buildWaterButton(provider, 100),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: _buildWaterButton(provider, 250),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: _buildWaterButton(provider, 500),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWaterButton(WaterTrackingProvider provider, int amount) {
    return ElevatedButton(
      onPressed: () => provider.addWaterIntake(amount),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      child: Text('+ $amount ml'),
    );
  }

  Widget _buildPostureMonitorCard() {
    return Consumer<PostureProvider>(
      builder: (context, provider, _) {
        final isMonitoring = provider.isMonitoring;
        final status = provider.currentStatus;

        String statusText = 'Not monitoring';
        Color statusColor = Colors.grey;

        if (isMonitoring) {
          switch (status) {
            case PostureStatus.good:
              statusText = 'Posture is good';
              statusColor = Colors.green;
              break;
            case PostureStatus.slouching:
              statusText = 'You are slouching!';
              statusColor = Colors.orange;
              break;
            case PostureStatus.tooClose:
              statusText = 'You are too close to the screen!';
              statusColor = Colors.red;
              break;
            default:
              statusText = 'Analyzing...';
              statusColor = Colors.blue;
          }
        }

        return WellnessCard(
          title: 'Posture Monitor',
          onTap: () {
            // Navigate to posture monitor detail screen
          },
          trailing: Switch(
            value: isMonitoring,
            onChanged: (value) async {
              if (value) {
                if (!provider.hasPermission) {
                  await provider.requestCameraPermission();
                }
                if (provider.hasPermission) {
                  await provider.initializeCamera();
                  await provider.startPostureMonitoring();
                }
              } else {
                await provider.stopPostureMonitoring();
              }
            },
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Icon(
                isMonitoring ? Icons.videocam : Icons.videocam_off,
                size: 48,
                color: isMonitoring ? Colors.green : Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              if (isMonitoring) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Sensitivity: '),
                    Slider(
                      value: provider.sensitivityLevel.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: provider.sensitivityLevel.toString(),
                      onChanged: (value) =>
                          provider.updateSensitivity(value.toInt()),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildExercisesCard() {
    return Consumer<ExerciseProvider>(
      builder: (context, provider, _) {
        final recommended = provider.recommendedExercises;
        final isLoading = provider.isLoading;
        final isExerciseActive = provider.isExerciseActive;
        final currentExercise = provider.currentExercise;
        final remainingTime = provider.remainingTime;

        return WellnessCard(
          title: 'Desk Exercises',
          isLoading: isLoading,
          onTap: () {
            // Navigate to exercises detail screen
          },
          child: isExerciseActive && currentExercise != null
              ? Column(
                  children: [
                    Text(
                      currentExercise.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TimerWidget(
                      duration: remainingTime,
                      progress: 1 - (remainingTime.inSeconds /
                          currentExercise.recommendedDuration.inSeconds),
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: () => provider.stopExercise(completed: false),
                          child: const Text('Stop'),
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recommended Exercises:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (recommended.isEmpty)
                      const Text('No recommended exercises available')
                    else
                      ...recommended.take(3).map((exercise) =>
                        ListTile(
                          title: Text(exercise.title),
                          subtitle: Text(
                            '${exercise.targetAreas.map((e) => e.toString().split('.').last).join(", ")} • '
                            '${exercise.recommendedDuration.inMinutes} min',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => provider.startExercise(exercise),
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ).toList(),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _refreshData(BuildContext context) async {
    final waterProvider = Provider.of<WaterTrackingProvider>(context, listen: false);
    await waterProvider.refreshData();

    final analyticsProvider = Provider.of<AnalyticsProvider>(context, listen: false);
    await analyticsProvider.refreshData();

    final exerciseProvider = Provider.of<ExerciseProvider>(context, listen: false);
    await exerciseProvider.refreshData();
  }
}
