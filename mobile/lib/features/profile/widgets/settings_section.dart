import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/provider/theme_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../reminders/screens/reminders_screen.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    // watch rebuilds this widget whenever the theme changes
    final themeProvider = context.watch<ThemeProvider>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.notifications_none,
            title: 'Notifications',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RemindersScreen()),
              );
            },
          ),

          // ── Dark Mode toggle ─────────────────────────────────────────────
          SwitchListTile(
            value: themeProvider.isDark,
            activeThumbColor: scheme.primary,
            secondary: Icon(
              themeProvider.isDark ? Icons.dark_mode : Icons.dark_mode_outlined,
              color: scheme.primary,
            ),
            title: Text(
              'Dark Mode',
              style: TextStyle(
                color: tokens.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              themeProvider.isDark ? 'On' : 'Off',
              style: TextStyle(color: tokens.textSecondary, fontSize: 12),
            ),
            onChanged: themeProvider.setDark,
          ),

          _SettingsTile(
            icon: Icons.logout,
            title: 'Logout',
            isLogout: true,
            onTap: () async {
              await NotificationService.cancelAllReminders();
              await AppPreferences.logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Single settings tile ──────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isLogout;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final color = isLogout ? scheme.error : scheme.primary;
    final textColor = isLogout ? scheme.error : tokens.textPrimary;

    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
      ),
      trailing: isLogout
          ? null
          : Icon(Icons.chevron_right, color: tokens.textSecondary),
    );
  }
}
