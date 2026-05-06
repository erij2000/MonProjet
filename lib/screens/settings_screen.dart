import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool soundEnabled = true;
  String selectedLanguage = "FR";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("⚙️ Paramètres"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [

          // 🌙 DARK MODE
          Card(
            child: SwitchListTile(
              title: const Text("Mode sombre 🌙"),
              subtitle: const Text("Activer le thème sombre"),
              value: widget.isDarkMode,
              onChanged: (value) {
                widget.onThemeChanged(value);
              },
            ),
          ),

          // 🔔 NOTIFICATIONS
          Card(
            child: SwitchListTile(
              title: const Text("Notifications 🔔"),
              subtitle: const Text("Recevoir des rappels"),
              value: notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  notificationsEnabled = value;
                });
              },
            ),
          ),

          // 🔊 SONS
          Card(
            child: SwitchListTile(
              title: const Text("Sons 🔊"),
              subtitle: const Text("Activer les sons"),
              value: soundEnabled,
              onChanged: (value) {
                setState(() {
                  soundEnabled = value;
                });
              },
            ),
          ),

          // 🌐 LANGUE
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: const Text("Langue 🌐"),
              subtitle: Text("Langue actuelle : $selectedLanguage"),
              onTap: () {
                _showLanguageDialog();
              },
            ),
          ),

          const SizedBox(height: 20),

          // ℹ️ ABOUT
          const Center(
            child: Text(
              "Smart Notes Organizer AI\nVersion 1.0",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // 🌐 DIALOG LANGUE
  // =========================
  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Choisir la langue"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption("FR"),
              _buildLanguageOption("EN"),
              _buildLanguageOption("AR"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(String lang) {
    return RadioListTile(
      title: Text(lang),
      value: lang,
      groupValue: selectedLanguage,
      onChanged: (value) {
        setState(() {
          selectedLanguage = value.toString();
        });
        Navigator.pop(context);
      },
    );
  }
}