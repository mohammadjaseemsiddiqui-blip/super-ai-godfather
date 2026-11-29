import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override State<DashboardScreen> createState() => _DashboardScreenState();
}
class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _isLocal = false;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final data = await api.dashboard();
      setState(() { _data = data; _error = null; _isLocal = api.isLocalMode || data['mode'] == 'offline'; });
    } catch (e) { setState(() => _error = e.toString()); }
  }
  Widget _card(String label, Object? value) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: GodfatherTheme.textMuted)),
      const SizedBox(height: 6),
      Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    ])),
  );
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SUPER AI GODFATHER'), actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
      ]),
      bottomNavigationBar: const GodfatherNav(currentIndex: 0),
      body: _error != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Backend unreachable: $_error\nStart the backend (see INSTALL.md) and check Settings - API base URL.', textAlign: TextAlign.center)))
          : _data == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(padding: const EdgeInsets.all(16), children: [
                    if (_isLocal)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Offline mode — data stored on this phone',
                            style: TextStyle(color: GodfatherTheme.textMuted),
                          ),
                        ),
                      ),
                    if (_isLocal) const SizedBox(height: 12),
                    Row(children: [Expanded(child: _card('Total Projects', _data!['total_projects'])), const SizedBox(width: 12), Expanded(child: _card('Active AI Tasks', _data!['active_tasks']))]),
                    const SizedBox(height: 12),
                    Row(children: [Expanded(child: _card('Completed Tasks', _data!['completed_tasks'])), const SizedBox(width: 12), Expanded(child: _card('Customers', _data!['total_customers']))]),
                    const SizedBox(height: 12),
                    Row(children: [Expanded(child: _card('Leads', _data!['total_leads'])), const SizedBox(width: 12), Expanded(child: _card('Revenue', _data!['revenue']))]),
                    const SizedBox(height: 12),
                    Row(children: [Expanded(child: _card('Expenses', _data!['expenses'])), const SizedBox(width: 12), Expanded(child: _card('Profit', _data!['profit']))]),
                    const SizedBox(height: 20),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final item in const [('AI Chat', '/chat'), ('Autonomous Agent', '/autonomous'), ('Software Builder', '/builder'), ('Research', '/research'), ('Customers', '/customers'), ('Automation', '/automation'), ('Finance', '/finance'), ('Projects', '/projects'), ('Self Upgrade', '/self-upgrade')])
                        ElevatedButton(onPressed: () => Navigator.pushNamed(context, item.$2), child: Text(item.$1)),
                    ]),
                  ]),
                ),
    );
  }
}
