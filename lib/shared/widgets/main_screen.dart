import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../features/break_reminder/providers/break_reminder_provider.dart';
import '../../features/water_tracker/providers/water_tracking_provider.dart';
import '../../features/posture_monitor/providers/posture_provider.dart';
import '../../features/exercise/providers/exercise_provider.dart';
import '../../features/analytics/providers/analytics_provider.dart';
import '../widgets/wellness_card.dart';
import './home_screen.dart';
import './settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize data
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Trigger initial data loading in providers
    final breakProvider = Provider.of<BreakReminderProvider>(context, listen: false);
    if (!breakProvider.isInitialized) {
      // Wait for initialization if needed
    }

    final waterProvider = Provider.of<WaterTrackingProvider>(context, listen: false);
    final analyticsProvider = Provider.of<AnalyticsProvider>(context, listen: false);

    // You could pre-load some data here if needed
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle app lifecycle changes
    switch (state) {
      case AppLifecycleState.resumed:
        // App is in the foreground
        _onAppResumed();
        break;
      case AppLifecycleState.inactive:
        // App is inactive
        break;
      case AppLifecycleState.paused:
        // App is in the background
        _onAppPaused();
        break;
      case AppLifecycleState.detached:
        // App is detached
        break;
      default:
        break;
    }
  }

  void _onAppResumed() {
    // Refresh data when app resumes
    final waterProvider = Provider.of<WaterTrackingProvider>(context, listen: false);
    waterProvider.refreshData();

    final analyticsProvider = Provider.of<AnalyticsProvider>(context, listen: false);
    analyticsProvider.refreshData();
  }

  void _onAppPaused() {
    // Perform any cleanup when app is paused
    // e.g., save state, stop timers that aren't needed in background
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                _showQuickActionsMenu(context);
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showQuickActionsMenu(BuildContext context) {
    final breakProvider = Provider.of<BreakReminderProvider>(context, listen: false);
    final waterProvider = Provider.of<WaterTrackingProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Quick Actions'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.timer),
                title: Text(breakProvider.isActive
                    ? 'Stop Break Timer'
                    : 'Start Break Timer'),
                onTap: () {
                  if (breakProvider.isActive) {
                    breakProvider.stopBreakReminder();
                  } else {
                    breakProvider.startBreakReminder();
                  }
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.water_drop),
                title: const Text('Add Water (250ml)'),
                onTap: () {
                  waterProvider.addWaterIntake(250);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.fitness_center),
                title: const Text('Quick Exercise'),
                onTap: () {
                  // Navigate to quick exercise
                  Navigator.pop(context);
                  _navigateToQuickExercise();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _navigateToQuickExercise() {
    // Navigate to exercise screen
    // This would be implemented with a proper navigation system
  }
}
