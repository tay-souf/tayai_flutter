import 'package:flutter/material.dart';
import '../chat/chat_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<String> onNavigate;
  final String activeTab;

  const DashboardScreen({
    super.key,
    required this.onNavigate,
    this.activeTab = 'dashboard',
  });

  @override
  Widget build(BuildContext context) {
    // The Dashboard is essentially the Chat Screen in the new Kimi design!
    // It acts as the initial empty chat state.
    return const ChatScreen(agent: 'general');
  }
}
