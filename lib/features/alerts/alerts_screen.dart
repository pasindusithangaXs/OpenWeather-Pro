import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weathersphere_pro/core/widgets/gradient_background.dart';
import 'package:weathersphere_pro/services/notification/notification_service.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  bool _alertsEnabled = true;
  bool _severeWeatherAlerts = true;
  bool _dailyForecastAlerts = false;
  bool _rainAlerts = true;
  bool _temperatureAlerts = false;

  @override
  void initState() {
    super.initState();
    _loadAlertSettings();
  }

  Future<void> _loadAlertSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _alertsEnabled = prefs.getBool('alerts_enabled') ?? true;
      _severeWeatherAlerts = prefs.getBool('severe_weather_alerts') ?? true;
      _dailyForecastAlerts = prefs.getBool('daily_forecast_alerts') ?? false;
      _rainAlerts = prefs.getBool('rain_alerts') ?? true;
      _temperatureAlerts = prefs.getBool('temperature_alerts') ?? false;
    });
  }

  Future<void> _saveAlertSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Alerts'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: GradientBackground(
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Alert Settings',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Enable Weather Alerts'),
                    subtitle: const Text('Receive notifications about weather conditions'),
                    value: _alertsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _alertsEnabled = value;
                      });
                      _saveAlertSetting('alerts_enabled', value);
                      if (value) {
                        NotificationService.showNotification(
                          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
                          title: 'Weather Alerts Enabled',
                          body: 'You will now receive weather alerts',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_alertsEnabled) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alert Types',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Severe Weather Alerts'),
                      subtitle: const Text('Storms, hurricanes, tornadoes'),
                      value: _severeWeatherAlerts,
                      onChanged: (value) {
                        setState(() {
                          _severeWeatherAlerts = value;
                        });
                        _saveAlertSetting('severe_weather_alerts', value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Rain Alerts'),
                      subtitle: const Text('Notifications when rain is expected'),
                      value: _rainAlerts,
                      onChanged: (value) {
                        setState(() {
                          _rainAlerts = value;
                        });
                        _saveAlertSetting('rain_alerts', value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Temperature Alerts'),
                      subtitle: const Text('Extreme hot or cold temperatures'),
                      value: _temperatureAlerts,
                      onChanged: (value) {
                        setState(() {
                          _temperatureAlerts = value;
                        });
                        _saveAlertSetting('temperature_alerts', value);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Daily Forecast'),
                      subtitle: const Text('Daily weather summary'),
                      value: _dailyForecastAlerts,
                      onChanged: (value) {
                        setState(() {
                          _dailyForecastAlerts = value;
                        });
                        _saveAlertSetting('daily_forecast_alerts', value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Active Alerts',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildAlertItem(
                      context,
                      'No active alerts',
                      'All clear! No severe weather conditions detected.',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ],
                ),
              ),
            ),
          ] else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_off,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Alerts Disabled',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enable alerts to receive weather notifications',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      subtitle: Text(description),
    );
  }
}
