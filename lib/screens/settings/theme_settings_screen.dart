import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';

import '../../widgets/common/tay_background_glow.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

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
          app.t('Theme'),
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: TayBackgroundGlow(
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Material(
            color: const Color(0xFF1C1C1E),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ThemeOption(
                  icon: Icons.brightness_medium_outlined,
                  title: 'Follow System',
                  isSelected: app.themeMode == ThemeMode.system, // We need to handle this in AppState if supported, else just default or skip
                  onTap: () {
                    // Temporarily just setting dark or light, or if we have system we can set it.
                    // Assuming AppState supports ThemeMode.system
                    app.setTheme(ThemeMode.system);
                  },
                ),
                const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 54),
                _ThemeOption(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark mode',
                  isSelected: app.themeMode == ThemeMode.dark,
                  onTap: () {
                    app.setTheme(ThemeMode.dark);
                  },
                ),
                const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 54),
                _ThemeOption(
                  icon: Icons.light_mode_outlined,
                  title: 'Light mode',
                  isSelected: app.themeMode == ThemeMode.light,
                  onTap: () {
                    app.setTheme(ThemeMode.light);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE5E5EA), size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, color: Colors.blue, size: 20),
          ],
        ),
      ),
    );
  }
}
