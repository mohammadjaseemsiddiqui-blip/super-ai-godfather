import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/self_upgrade_prompt.dart';
import '../main.dart';
import '../theme.dart';

/// Self Upgrade screen.
///
/// Shows the owner's saved self-upgrade prompt, the current progress
/// (75% — 150 of 200 upgrades), and lets the owner type a new upgrade
/// instruction any time. Instructions are saved on the phone
/// (SharedPreferences) and shown on this screen, so they survive
/// restarts and become part of the prompt the app upgrades from.
class SelfUpgradeScreen extends StatefulWidget {
  const SelfUpgradeScreen({super.key});
  @override
  State<SelfUpgradeScreen> createState() => _SelfUpgradeScreenState();
}

class _SelfUpgradeScreenState extends State<SelfUpgradeScreen> {
  final _instruction = TextEditingController();
  List<String> _saved = [];
  String _promptText = SelfUpgradePrompt.prompt;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Prefer the bundled prompt file; fall back to the Dart constant.
    try {
      final text = await rootBundle.loadString('assets/self_upgrade_prompt.txt');
      if (text.trim().isNotEmpty) _promptText = text;
    } catch (_) {
      // Asset missing (e.g. old build) — the Dart constant is the fallback.
    }
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _saved = prefs.getStringList(SelfUpgradePrompt.extraInstructionsKey) ?? []);
    }
  }

  Future<void> _saveInstruction() async {
    final text = _instruction.text.trim();
    if (text.isEmpty) return;
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    final updated = [..._saved, text];
    await prefs.setStringList(SelfUpgradePrompt.extraInstructionsKey, updated);
    _instruction.clear();
    if (mounted) {
      setState(() {
        _saved = updated;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upgrade instruction saved on this phone')),
      );
    }
  }

  Future<void> _removeInstruction(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = [..._saved]..removeAt(index);
    await prefs.setStringList(SelfUpgradePrompt.extraInstructionsKey, updated);
    if (mounted) setState(() => _saved = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Self Upgrade')),
      bottomNavigationBar: const GodfatherNav(currentIndex: 2),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${SelfUpgradePrompt.donePercent.toStringAsFixed(0)}% complete',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${SelfUpgradePrompt.doneCount} of ${SelfUpgradePrompt.totalCount} upgrades done — '
                    'Tested ${SelfUpgradePrompt.testedCount}, '
                    'Implemented ${SelfUpgradePrompt.implementedCount}, '
                    'Requires external ${SelfUpgradePrompt.requiresExternalCount}, '
                    'Not started ${SelfUpgradePrompt.notStartedCount}.',
                    style: const TextStyle(color: GodfatherTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: SelfUpgradePrompt.donePercent / 100,
                    backgroundColor: GodfatherTheme.darkGrey,
                    color: GodfatherTheme.electricBlue,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Target: 100% (200 of 200). The app keeps upgrading itself from the saved prompt below.',
                    style: TextStyle(color: GodfatherTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Saved self-upgrade prompt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_promptText, style: const TextStyle(height: 1.5)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Tell the app what to upgrade next', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _instruction,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'New upgrade instruction (English or Roman Urdu)',
              hintText: 'Example: Build the WhatsApp outreach transport next',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _saveInstruction,
              child: Text(_saving ? 'Saving...' : 'Save instruction'),
            ),
          ),
          const SizedBox(height: 16),
          if (_saved.isNotEmpty) ...[
            const Text('Your saved instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (var i = 0; i < _saved.length; i++)
              Card(
                child: ListTile(
                  title: Text(_saved[i]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeInstruction(i),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Rules: no feature is marked done unless it is tested and actually works. '
            'No message, payment or publishing without your approval for that exact action. '
            'The saved Gmail is used only for this AI agent.',
            style: TextStyle(color: GodfatherTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
