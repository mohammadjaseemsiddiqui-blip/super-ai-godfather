import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  final _url = TextEditingController();
  @override void initState() { super.initState(); api.baseUrl.then((u) => setState(() => _url.text = u)); }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      bottomNavigationBar: const GodfatherNav(currentIndex: 4),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _url, decoration: const InputDecoration(labelText: 'API base URL (e.g. http://localhost:8000 or Tailscale IP)')),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async { await api.setBaseUrl(_url.text.trim()); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API base URL saved'))); },
            child: const Text('Save API URL'),
          )),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async { await api.logout(); if (mounted) Navigator.pushReplacementNamed(context, '/login'); },
            child: const Text('Sign out'),
          )),
          const SizedBox(height: 20),
          const Text('Ollama: local AI, model llama3.1 by default. No unlimited usage - limited by your hardware. See README.md.', style: TextStyle(color: GodfatherTheme.textMuted)),
        ]),
      ),
    );
  }
}
