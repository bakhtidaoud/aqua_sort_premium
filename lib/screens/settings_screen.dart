import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/audio_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Box _settingsBox;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _settingsBox = Hive.box('settings');
    setState(() {
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildSectionTitle("AUDIO"),
                    _buildSettingsCard([
                      _buildToggleTile(
                        "Music",
                        "music_enabled",
                        Icons.music_note_rounded,
                      ),
                      _buildVolumeSlider(),
                      _buildToggleTile(
                        "Sound Effects",
                        "sfx_enabled",
                        Icons.volume_up_rounded,
                      ),
                    ]),
                    const SizedBox(height: 30),
                    _buildSectionTitle("HAPTICS"),
                    _buildSettingsCard([
                      _buildToggleTile(
                        "Vibration",
                        "vibration_enabled",
                        Icons.vibration_rounded,
                      ),
                    ]),
                    const SizedBox(height: 30),
                    _buildSectionTitle("ABOUT"),
                    _buildSettingsCard([
                      _buildInfoTile("Version", "1.0.0"),
                      _buildInfoTile("Developer", "Antigravity AI"),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              "SETTINGS",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _buildToggleTile(String title, String key, IconData icon) {
    final bool value = _settingsBox.get(key, defaultValue: true);

    return ListTile(
      leading: Icon(icon, color: Colors.white.withOpacity(0.7)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Switch(
        value: value,
        activeThumbColor: const Color(0xFF00F2FE),
        onChanged: (newValue) {
          setState(() {
            _settingsBox.put(key, newValue);
            AudioService.refreshSettings();
          });
        },
      ),
    );
  }

  Widget _buildVolumeSlider() {
    final double value = _settingsBox.get('music_volume', defaultValue: 0.5);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.volume_down_rounded,
                color: Colors.white.withOpacity(0.7),
                size: 18,
              ),
              const SizedBox(width: 12),
              const Text(
                "Music Volume",
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              const Spacer(),
              Text(
                "${(value * 100).toInt()}%",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            activeColor: const Color(0xFF00F2FE),
            inactiveColor: Colors.white.withOpacity(0.1),
            onChanged: (newValue) {
              setState(() {
                _settingsBox.put('music_volume', newValue);
                AudioService.refreshSettings();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Text(
        value,
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
