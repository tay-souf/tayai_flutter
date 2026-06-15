import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';

import 'theme_settings_screen.dart';
import 'language_settings_screen.dart';
import 'profile_settings_screen.dart';
import 'memory_space_screen.dart';
import 'notification_settings_screen.dart';
import 'account_security_screen.dart';
import '../pro/pro_screen.dart';

import '../../widgets/common/tay_background_glow.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          app.t('Settings'),
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: TayBackgroundGlow(
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Group 1
                _SettingsGroup(
                  children: [
                    _SettingsItem(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal Profile',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()));
                      },
                    ),
                    _SettingsItem(
                      icon: Icons.auto_awesome_rounded, 
                      title: 'Subscription', 
                      subtitle: Builder(
                        builder: (context) {
                          if (app.user?['current_plan'] == null || app.user!['current_plan']['ends_at'] == null || app.user!['current_plan']['starts_at'] == null) {
                            return const SizedBox.shrink();
                          }
                          
                          final endsAtStr = app.user!['current_plan']['ends_at'];
                          final startsAtStr = app.user!['current_plan']['starts_at'];
                          
                          DateTime endsAt;
                          DateTime startsAt;
                          try {
                            endsAt = DateTime.parse(endsAtStr);
                            startsAt = DateTime.parse(startsAtStr);
                          } catch (e) {
                            return const SizedBox.shrink();
                          }
                          
                          final totalDays = endsAt.difference(startsAt).inDays;
                          final passedDays = DateTime.now().difference(startsAt).inDays;
                          double progress = totalDays > 0 ? (passedDays / totalDays) : 0;
                          progress = progress.clamp(0.0, 1.0);
                          
                          final baseColor = Color.lerp(Colors.greenAccent, Colors.redAccent, progress) ?? Colors.greenAccent;
                          
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  app.t('nextPayment'),
                                  style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 11, fontWeight: FontWeight.w400),
                                ),
                                const SizedBox(width: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: baseColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: baseColor.withOpacity(0.3)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.calendar_month_rounded, color: baseColor.withOpacity(0.9), size: 10),
                                          const SizedBox(width: 4),
                                          Text(
                                            endsAtStr,
                                            style: TextStyle(color: baseColor, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      ),
                      trailingText: app.user?['current_plan'] != null 
                          ? '${app.user!['current_plan']['name']} (${app.user!['current_plan']['billing_cycle'] == 'annually' ? app.t('Yearly') : app.t('Monthly')})' 
                          : app.t('Free Plan'),
                      onTap: () {
                        final currentPlanId = app.user?['current_plan']?['id'];
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ProScreen(initialPlanId: currentPlanId)));
                      },
                    ),
                    _SettingsItem(
                      icon: Icons.gpp_good_outlined, 
                      title: 'Account Security',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountSecurityScreen()));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Group 2
                const _SettingsSectionTitle(title: 'Personalization'),
                _SettingsGroup(
                  children: [
                    _SettingsItem(
                      icon: Icons.offline_bolt_outlined, 
                      title: 'Memory Space',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const MemorySpaceScreen()));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Group 3
                const _SettingsSectionTitle(title: 'General'),
                _SettingsGroup(
                  children: [
                    _SettingsItem(icon: Icons.volume_up_outlined, title: 'Play Voice', trailingText: 'Tintin'),
                    _SettingsItem(
                      icon: Icons.light_mode_outlined,
                      title: 'Theme',
                      trailingText: app.themeMode == ThemeMode.system ? 'System' : (app.isDark ? 'Dark mode' : 'Light mode'),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ThemeSettingsScreen()));
                      },
                    ),
                    _SettingsItem(
                      icon: Icons.translate_rounded,
                      title: 'Language',
                      trailingText: app.lang.toUpperCase(), // Display current language code
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSettingsScreen()));
                      },
                    ),
                    _SettingsItem(
                      icon: Icons.notifications_none_rounded, 
                      title: 'Notification Settings',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()));
                      },
                    ),
                    _SettingsItem(icon: Icons.manage_accounts_outlined, title: 'Permission Management'),
                  ],
                ),
                const SizedBox(height: 24),

                // Group 4
                const _SettingsSectionTitle(title: 'Get Help'),
                _SettingsGroup(
                  children: [
                    _SettingsItem(icon: Icons.help_outline_rounded, title: 'Help Center'),
                    _SettingsItem(icon: Icons.mail_outline_rounded, title: 'Feedback'),
                  ],
                ),
                const SizedBox(height: 24),

                // Group 5
                const _SettingsSectionTitle(title: 'About'),
                _SettingsGroup(
                  children: [
                    _SettingsItem(icon: Icons.info_outline_rounded, title: 'About TayAI'),
                    _SettingsItem(icon: Icons.arrow_circle_up_outlined, title: 'Check for updates', trailingText: '2.7.5'),
                  ],
                ),
                const SizedBox(height: 32),

                // Log Out Button
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Material(
                    color: const Color(0xFF1C1C1E),
                    child: InkWell(
                      onTap: () {
                        app.setLoggedIn(false, null);
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: const Center(
                          child: Text(
                            'Log Out',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Footer
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'Model Name: Plinee',
                        style: TextStyle(color: Color(0xFF666666), fontSize: 12),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Version 1.0.0 (Build 82)',
                        style: TextStyle(color: Color(0xFF666666), fontSize: 11),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Server Location: US-East',
                        style: TextStyle(color: Color(0xFF666666), fontSize: 11),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Data processing strictly confidential',
                        style: TextStyle(color: Color(0xFF666666), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: const Color(0xFF1C1C1E),
        child: Column(
          children: children.asMap().entries.map((entry) {
            final index = entry.key;
            final child = entry.value;
            if (index == children.length - 1) return child;
            return Column(
              children: [
                child,
                const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 54),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  final String title;
  const _SettingsSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? subtitle;
  final String? trailingText;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE5E5EA), size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  if (subtitle != null) subtitle!,
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 14),
              ),
              const SizedBox(width: 8),
            ],
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF5E5E60), size: 14),
          ],
        ),
      ),
    );
  }
}
