import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../features/break_reminder/providers/break_reminder_provider.dart';
import '../../features/water_tracker/providers/water_tracking_provider.dart';
import '../../features/posture_monitor/providers/posture_provider.dart';
import '../../features/break_reminder/models/break_settings.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import '../widgets/wellness_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _canCheckBiometrics = false;
  bool _isBiometricsEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    bool canCheckBiometrics;
    try {
      canCheckBiometrics = await _localAuth.canCheckBiometrics;
    } on PlatformException {
      canCheckBiometrics = false;
    }

    if (!mounted) return;

    setState(() {
      _canCheckBiometrics = canCheckBiometrics;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAppearanceSettings(),
              _buildBreakReminderSettings(),
              _buildWaterTrackerSettings(),
              _buildPrivacySettings(),
              _buildAboutSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceSettings() {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return WellnessCard(
          title: 'Appearance',
          child: Column(
            children: [
              ListTile(
                title: const Text('Theme'),
                trailing: DropdownButton<ThemeMode>(
                  value: themeProvider.themeMode,
                  onChanged: (ThemeMode? newValue) {
                    if (newValue != null) {
                      themeProvider.setThemeMode(newValue);
                    }
                  },
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System Default'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreakReminderSettings() {
    return Consumer<BreakReminderProvider>(
      builder: (context, provider, _) {
        // Get current settings or defaults
        final settings = provider.settings;

        return WellnessCard(
          title: 'Break Reminder Settings',
          child: Column(
            children: [
              ListTile(
                title: const Text('Work Duration'),
                subtitle: Text('${settings.workDuration.inMinutes} minutes'),
                trailing: SizedBox(
                  width: 120,
                  child: Slider(
                    min: 5,
                    max: 120,
                    divisions: 23,
                    value: settings.workDuration.inMinutes.toDouble(),
                    label: '${settings.workDuration.inMinutes} min',
                    onChanged: (value) {
                      final newSettings = settings.copyWith(
                        workDuration: Duration(minutes: value.toInt()),
                      );
                      provider.saveSettings(newSettings);
                    },
                  ),
                ),
              ),
              ListTile(
                title: const Text('Break Duration'),
                subtitle: Text('${settings.breakDuration.inMinutes} minutes'),
                trailing: SizedBox(
                  width: 120,
                  child: Slider(
                    min: 1,
                    max: 60,
                    divisions: 59,
                    value: settings.breakDuration.inMinutes.toDouble(),
                    label: '${settings.breakDuration.inMinutes} min',
                    onChanged: (value) {
                      final newSettings = settings.copyWith(
                        breakDuration: Duration(minutes: value.toInt()),
                      );
                      provider.saveSettings(newSettings);
                    },
                  ),
                ),
              ),
              SwitchListTile(
                title: const Text('Smart Break Detection'),
                subtitle: const Text('Use sensors to detect activity'),
                value: settings.smartDetectionEnabled,
                onChanged: (value) {
                  final newSettings = settings.copyWith(
                    smartDetectionEnabled: value,
                  );
                  provider.saveSettings(newSettings);
                },
              ),
              SwitchListTile(
                title: const Text('20-20-20 Rule'),
                subtitle: const Text('Look at something 20 feet away for 20 seconds every 20 minutes'),
                value: settings.twentyTwentyTwentyEnabled,
                onChanged: (value) {
                  final newSettings = settings.copyWith(
                    twentyTwentyTwentyEnabled: value,
                  );
                  provider.saveSettings(newSettings);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWaterTrackerSettings() {
    return Consumer<WaterTrackingProvider>(
      builder: (context, provider, _) {
        return WellnessCard(
          title: 'Water Tracker Settings',
          child: Column(
            children: [
              ListTile(
                title: const Text('Daily Water Goal'),
                subtitle: Text('${provider.targetAmount} milliliters'),
                trailing: SizedBox(
                  width: 120,
                  child: Slider(
                    min: 1500,
                    max: 4000,
                    divisions: 25,
                    value: provider.targetAmount.toDouble(),
                    label: '${provider.targetAmount} ml',
                    onChanged: (value) {
                      provider.updateWaterTarget(value.toInt());
                    },
                  ),
                ),
              ),
              FutureBuilder<int>(
                future: provider.getWeatherAdjustedTarget(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const ListTile(
                      title: Text('Weather Adjusted Recommendation'),
                      subtitle: Text('Calculating...'),
                    );
                  } else if (snapshot.hasError) {
                    return const ListTile(
                      title: Text('Weather Adjusted Recommendation'),
                      subtitle: Text('Not available'),
                    );
                  } else {
                    return ListTile(
                      title: const Text('Weather Adjusted Recommendation'),
                      subtitle: Text('${snapshot.data ?? provider.targetAmount} milliliters'),
                      trailing: IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => setState(() {}),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPrivacySettings() {
    return Consumer<PostureProvider>(
      builder: (context, provider, _) {
        return WellnessCard(
          title: 'Privacy & Security',
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Camera Permission'),
                subtitle: const Text('Required for posture monitoring'),
                value: provider.hasPermission,
                onChanged: (value) async {
                  if (value) {
                    await provider.requestCameraPermission();
                    setState(() {}); // Refresh UI after permission request
                  }
                },
              ),
              if (_canCheckBiometrics)
                SwitchListTile(
                  title: const Text('Biometric Authentication'),
                  subtitle: const Text('Add an extra layer of security'),
                  value: _isBiometricsEnabled,
                  onChanged: (value) async {
                    if (value) {
                      try {
                        final authenticated = await _localAuth.authenticate(
                          localizedReason: 'Authenticate to enable biometrics',
                        );

                        if (authenticated && mounted) {
                          setState(() {
                            _isBiometricsEnabled = true;
                          });
                        }
                      } catch (e) {
                        debugPrint('Error with biometric authentication: $e');
                      }
                    } else {
                      setState(() {
                        _isBiometricsEnabled = false;
                      });
                    }
                  },
                ),
              const ListTile(
                title: Text('Data Storage'),
                subtitle: Text('All data is stored locally on your device'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAboutSection() {
    return WellnessCard(
      title: 'About',
      child: Column(
        children: [
          const ListTile(
            title: Text('Wellness App'),
            subtitle: Text('Version 1.0.0'),
          ),
          ListTile(
            title: const Text('Terms of Service'),
            onTap: () {
              // Open Terms of Service
            },
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            onTap: () {
              // Open Privacy Policy
            },
          ),
        ],
      ),
    );
  }
}
