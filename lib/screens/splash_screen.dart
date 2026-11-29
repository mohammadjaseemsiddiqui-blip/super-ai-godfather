import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/login');
    });
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GodfatherTheme.black,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.psychology, size: 88, color: GodfatherTheme.electricBlue),
          SizedBox(height: 16),
          Text('SUPER AI GODFATHER', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('AI Business Automation', style: TextStyle(color: GodfatherTheme.textMuted)),
          SizedBox(height: 32),
          CircularProgressIndicator(color: GodfatherTheme.purple),
        ]),
      ),
    );
  }
}
