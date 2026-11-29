import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class AutonomousAgentScreen extends StatefulWidget {
  const AutonomousAgentScreen({super.key});
  @override State<AutonomousAgentScreen> createState() => _AutonomousAgentScreenState();
}
class _AutonomousAgentScreenState extends State<AutonomousAgentScreen> {
  final _goal = TextEditingController();
  List<dynamic> _tasks = [];
  String? _error;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final tasks = await api.listTasks();
      setState(() { _tasks = tasks; _error = null; });
    } catch (e) { setState(() => _error = e.toString()); }
  }
  Future<void> _createPlan() async {
    final goal = _goal.text.trim();
    if (goal.isEmpty) return;
    final steps = [
      'Research the market for: $goal',
      'Create a development plan',
      'Generate the software',
      'Test the software',
      'Prepare a product demonstration',
      'Find potential customers (lawful public sources)',
      'Prepare sales proposals',
      'Generate a performance report',
    ];
    try {
      for (final s in steps) {
        final external = s.contains('customers') || s.contains('proposals');
        await api.createTaskVia(s, external);
      }
      await _load();
    } catch (e) { setState(() => _error = e.toString()); }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Autonomous Agent')),
      bottomNavigationBar: const GodfatherNav(currentIndex: 2),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: _goal, decoration: const InputDecoration(labelText: 'Your goal, e.g. Build a canteen management software and find customers')),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _createPlan, child: const Text('Create plan')),
          const SizedBox(height: 8),
          const Text('Owner approval is required before any external message, payment, publishing, contract or destructive action.', style: TextStyle(color: GodfatherTheme.textMuted)),
          const SizedBox(height: 12),
          if (_error != null) Text('Error: $_error'),
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (ctx, i) {
                final t = _tasks[i] as Map<String, dynamic>;
                final awaiting = t['status'] == 'awaiting_approval';
                return Card(child: ListTile(
                  title: Text(t['title']?.toString() ?? ''),
                  subtitle: Text('Status: ${t['status']}'),
                  trailing: awaiting ? Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () async { await api.approveTask(t['id'] as int); await _load(); }),
                    IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () async { await api.rejectTask(t['id'] as int); await _load(); }),
                  ]) : null,
                ));
              },
            ),
          ),
        ]),
      ),
    );
  }
}
