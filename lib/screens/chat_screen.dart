import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _messages = <Map<String, String>>[];
  int? _conversationId;
  bool _busy = false;
  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    _controller.clear();
    setState(() { _messages.add({'role': 'user', 'content': text}); _busy = true; });
    try {
      final res = await api.chat(text, conversationId: _conversationId);
      setState(() {
        _conversationId = res['conversation_id'] as int?;
        _messages.add({'role': 'assistant', 'content': res['reply'] as String});
      });
    } catch (e) {
      setState(() => _messages.add({'role': 'assistant', 'content': 'Error: $e'}));
    } finally { setState(() => _busy = false); }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Master AI Agent')),
      bottomNavigationBar: const GodfatherNav(currentIndex: 1),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (ctx, i) {
              final m = _messages[i];
              final mine = m['role'] == 'user';
              return Align(
                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                child: Card(
                  color: mine ? GodfatherTheme.electricBlue : GodfatherTheme.cardGrey,
                  child: Padding(padding: const EdgeInsets.all(12), child: Text(m['content'] ?? '')),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(child: TextField(controller: _controller, decoration: const InputDecoration(hintText: 'Ask the Master AI Agent...'), onSubmitted: (_) => _send())),
            const SizedBox(width: 8),
            IconButton(icon: const Icon(Icons.send, color: GodfatherTheme.electricBlue), onPressed: _send),
          ]),
        ),
      ]),
    );
  }
}
