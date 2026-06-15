import 'package:flutter/material.dart';

import '../../../core/storage/app_preferences.dart';
import '../widgets/bmi_card.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/goal_card.dart';
import '../widgets/lifestyle_card.dart';
import '../widgets/profile_header.dart';
import '../widgets/settings_section.dart';
import '../widgets/user_info_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _refresh() async => setState(() {});

  Future<void> _openEditSheet() async {
    final current = AppPreferences.getUser();
    final updated = await showEditProfileSheet(context, current);
    if (updated != null && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = AppPreferences.getUser();

    // scaffoldBackgroundColor is provided by AppTheme — no override needed.
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ProfileHeader(user: user, onEditTap: _openEditSheet),
                const SizedBox(height: 24),
                UserInfoCard(user: user),
                const SizedBox(height: 16),
                LifestyleCard(user: user),
                const SizedBox(height: 16),
                GoalCard(user: user),
                const SizedBox(height: 16),
                BmiCard(user: user),
                const SizedBox(height: 16),
                const SettingsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
