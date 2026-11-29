import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await api.login(_email.text.trim(), _password.text);
      if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _busy ? null : _login, child: _busy ? const CircularProgressIndicator(color: Colors.white) : const Text('Sign in'))),
          TextButton(
            onPressed: () async {
              try {
                await api.register(_email.text.trim(), _password.text, 'Owner');
                if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
              } catch (e) { if (mounted) showError(context, e); }
            },
            child: const Text('Create owner account'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Offline mode: account is saved on this phone only. Connect a backend in Settings for AI chat.',
            style: TextStyle(color: GodfatherTheme.textMuted),
            textAlign: TextAlign.center,
          ),
        ]),
      ),
    );
  }
}
