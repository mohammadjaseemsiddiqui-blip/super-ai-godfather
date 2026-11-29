import 'package:flutter/material.dart';

import 'screens/automation_screen.dart';
import 'screens/business_research_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/finance_screen.dart';
import 'screens/login_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/self_upgrade_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/software_builder_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/autonomous_agent_screen.dart';
import 'services/api.dart';
import 'theme.dart';

void main() {
  runApp(const GodfatherApp());
}

class GodfatherApp extends StatelessWidget {
  const GodfatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SUPER AI GODFATHER',
      theme: GodfatherTheme.dark,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/chat': (_) => const ChatScreen(),
        '/autonomous': (_) => const AutonomousAgentScreen(),
        '/builder': (_) => const SoftwareBuilderScreen(),
        '/research': (_) => const BusinessResearchScreen(),
        '/customers': (_) => const CustomersScreen(),
        '/automation': (_) => const AutomationScreen(),
        '/finance': (_) => const FinanceScreen(),
        '/projects': (_) => const ProjectsScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/self-upgrade': (_) => const SelfUpgradeScreen(),
      },
    );
  }
}

/// Shared bottom navigation for the main screens.
/// Every item navigates to a real screen — no dead buttons.
class GodfatherNav extends StatelessWidget {
  const GodfatherNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _routes = ['/dashboard', '/chat', '/autonomous', '/projects', '/settings'];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: GodfatherTheme.darkGrey,
      selectedItemColor: GodfatherTheme.electricBlue,
      unselectedItemColor: GodfatherTheme.textMuted,
      onTap: (i) {
        if (i != currentIndex) {
          Navigator.pushReplacementNamed(context, _routes[i]);
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'AI Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'Agent'),
        BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Projects'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
    );
  }
}

/// Small helper: shows a real error from the API instead of a fake state.
Future<void> showError(BuildContext context, Object error) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Something went wrong'),
      content: Text(error.toString()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

final api = ApiService();
