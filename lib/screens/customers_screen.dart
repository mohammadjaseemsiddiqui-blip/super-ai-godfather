import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override State<CustomersScreen> createState() => _CustomersScreenState();
}
class _CustomersScreenState extends State<CustomersScreen> {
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
      appBar: AppBar(title: const Text('Customers')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Customer and lead management, loaded live from the backend.', style: TextStyle(color: GodfatherTheme.textMuted)),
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
              try { await api.createProject('Customers project', 'customers'); await _load(); }
              catch (e) { if (mounted) showError(context, e); }
            },
            child: const Text('Create project'),
          )),
        ]),
      ),
    );
  }
}
