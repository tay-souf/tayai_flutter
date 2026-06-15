import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';

class AccountSecurityScreen extends StatelessWidget {
  const AccountSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final userEmail = app.user?['email'] ?? 'User Email';

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Account Security',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _SecurityItem(
                    title: 'Google',
                    trailingText: userEmail,
                    showArrow: false,
                  ),
                  const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 16),
                  const _SecurityItem(
                    title: 'Phone number',
                    trailingText: 'Unlinked',
                    showArrow: true,
                  ),
                  const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 16),
                  const _SecurityItem(
                    title: 'WeChat',
                    trailingText: 'Unlinked',
                    showArrow: true,
                  ),
                  const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 16),
                  const _SecurityItem(
                    title: 'Apple ID',
                    trailingText: 'Unlinked',
                    showArrow: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            InkWell(
              onTap: () {
                // Delete account action
              },
              child: const Center(
                child: Text(
                  'Delete Account',
                  style: TextStyle(color: Color(0xFFEF4444), fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecurityItem extends StatelessWidget {
  final String title;
  final String trailingText;
  final bool showArrow;

  const _SecurityItem({
    required this.title,
    required this.trailingText,
    required this.showArrow,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          Row(
            children: [
              Text(
                trailingText,
                style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 16),
              ),
              if (showArrow) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF5E5E60), size: 14),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
