import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _temperatureUnit = AppConstants.defaultTemperatureUnit;
  String _windSpeedUnit = AppConstants.defaultWindSpeedUnit;
  String _pressureUnit = AppConstants.defaultPressureUnit;
  bool _soundsEnabled = false;
  bool _notificationsEnabled = true;
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }
  
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _temperatureUnit = prefs.getString(AppConstants.keyTemperatureUnit) ?? 
                        AppConstants.defaultTemperatureUnit;
      _windSpeedUnit = prefs.getString(AppConstants.keyWindSpeedUnit) ?? 
                      AppConstants.defaultWindSpeedUnit;
      _pressureUnit = prefs.getString(AppConstants.keyPressureUnit) ?? 
                      AppConstants.defaultPressureUnit;
      _soundsEnabled = prefs.getBool(AppConstants.keySoundsEnabled) ?? false;
      _notificationsEnabled = prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
    });
  }
  
  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        color: Colors.white,
        child: ListView(
        children: [
          _buildSectionHeader('Units'),
          _buildTemperatureUnitTile(),
          _buildWindSpeedUnitTile(),
          _buildPressureUnitTile(),
          _buildSectionHeader('Preferences'),
          _buildSwitchTile(
            'Enable Sounds',
            _soundsEnabled,
            (value) {
              setState(() {
                _soundsEnabled = value;
              });
              _saveSetting(AppConstants.keySoundsEnabled, value);
            },
            Icons.volume_up,
          ),
          _buildSwitchTile(
            'Enable Notifications',
            _notificationsEnabled,
            (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              _saveSetting(AppConstants.keyNotificationsEnabled, value);
            },
            Icons.notifications,
          ),
          _buildSectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            subtitle: const Text('WeatherSphere Pro v1.0.0'),
            onTap: () {
              Navigator.pushNamed(context, '/about');
            },
          ),
        ],
      ),
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
  
  Widget _buildTemperatureUnitTile() {
    return ListTile(
      leading: const Icon(Icons.thermostat),
      title: const Text('Temperature Unit'),
      subtitle: Text(_temperatureUnit == 'celsius' ? 'Celsius (°C)' : 'Fahrenheit (°F)'),
      trailing: DropdownButton<String>(
        value: _temperatureUnit,
        items: const [
          DropdownMenuItem(value: 'celsius', child: Text('Celsius (°C)')),
          DropdownMenuItem(value: 'fahrenheit', child: Text('Fahrenheit (°F)')),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _temperatureUnit = value;
            });
            _saveSetting(AppConstants.keyTemperatureUnit, value);
          }
        },
      ),
    );
  }
  
  Widget _buildWindSpeedUnitTile() {
    return ListTile(
      leading: const Icon(Icons.air),
      title: const Text('Wind Speed Unit'),
      subtitle: Text(_windSpeedUnit == 'kmh' ? 'km/h' : 'mph'),
      trailing: DropdownButton<String>(
        value: _windSpeedUnit,
        items: const [
          DropdownMenuItem(value: 'kmh', child: Text('km/h')),
          DropdownMenuItem(value: 'mph', child: Text('mph')),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _windSpeedUnit = value;
            });
            _saveSetting(AppConstants.keyWindSpeedUnit, value);
          }
        },
      ),
    );
  }
  
  Widget _buildPressureUnitTile() {
    return ListTile(
      leading: const Icon(Icons.speed),
      title: const Text('Pressure Unit'),
      subtitle: Text(_pressureUnit == 'hpa' ? 'hPa' : 'inHg'),
      trailing: DropdownButton<String>(
        value: _pressureUnit,
        items: const [
          DropdownMenuItem(value: 'hpa', child: Text('hPa')),
          DropdownMenuItem(value: 'inhg', child: Text('inHg')),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _pressureUnit = value;
            });
            _saveSetting(AppConstants.keyPressureUnit, value);
          }
        },
      ),
    );
  }
  
  Widget _buildSwitchTile(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      value: value,
      onChanged: onChanged,
    );
  }
}

