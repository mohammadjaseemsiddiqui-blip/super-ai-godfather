import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class SoftwareBuilderScreen extends StatefulWidget {
  const SoftwareBuilderScreen({super.key});
  @override State<SoftwareBuilderScreen> createState() => _SoftwareBuilderScreenState();
}
class _SoftwareBuilderScreenState extends State<SoftwareBuilderScreen> {
  List<dynamic> _items = [];
  String? _error;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final items = await api.listProjects();
      setState(() { _items = items; _error = null; });
    } catch (e) { setState(() => _error = e.toString()); }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Software Builder')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Canteen Management, POS, Attendance, Inventory, Factory, Employee - tap Create project to save a real project on the backend.', style: TextStyle(color: GodfatherTheme.textMuted)),
          const SizedBox(height: 12),
          if (_error != null) Text('Backend unreachable: $_error'),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (ctx, i) {
                final p = _items[i] as Map<String, dynamic>;
                return Card(child: ListTile(title: Text(p['name']?.toString() ?? ''), subtitle: Text('${p['type']} - ${p['status']}')));
              },
            ),
          ),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              try { await api.createProject('Software Builder project', 'software builder'); await _load(); }
              catch (e) { if (mounted) showError(context, e); }
            },
            child: const Text('Create project'),
          )),
        ]),
      ),
    );
  }
}
