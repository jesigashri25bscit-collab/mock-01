import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/preserva_brand.dart';
import 'forgot_password_screen.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatefulWidget {
  static const String routeName = '/settings';

  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _storyAlertsKey = 'preserva_pref_story_alerts';
  static const String _seasonalRemindersKey =
      'preserva_pref_seasonal_reminders';
  static const String _guideTipsKey = 'preserva_pref_guide_tips';

  bool _storyAlerts = true;
  bool _seasonalReminders = true;
  bool _guideTips = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }
    setState(() {
      _storyAlerts = prefs.getBool(_storyAlertsKey) ?? true;
      _seasonalReminders = prefs.getBool(_seasonalRemindersKey) ?? true;
      _guideTips = prefs.getBool(_guideTipsKey) ?? false;
      _loaded = true;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  void _showDocumentDialog({
    required String title,
    required IconData icon,
    required List<String> paragraphs,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: <Widget>[
              Icon(icon, color: AppColors.terracotta, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: paragraphs
                  .map(
                    (String text) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('CLOSE'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text(
            'Your saved foods and custom methods remain safely stored on this device.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await context.read<AuthProvider>().logout();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      WelcomeScreen.routeName,
      (Route<dynamic> route) => false,
    );
  }

  Widget _sectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      child: ArchivalKicker(
        text: title,
        color: AppColors.terracotta,
      ),
    );
  }

  Widget _cardGroup(List<Widget> children, ColorScheme colors) {
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: AppColors.antiqueGold.withValues(alpha: 0.42),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            children[i],
            if (i < children.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Widget _navTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required ThemeData theme,
    required ColorScheme colors,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? colors.primary,
        size: 22,
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(color: colors.onSurface),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: colors.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AuthUser? user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          // Notification Preferences
          _sectionLabel('Notification Preferences'),
          _cardGroup(
            <Widget>[
              SwitchListTile(
                secondary: Icon(Icons.auto_stories_outlined, color: colors.primary),
                title: Text(
                  'Weekly Heritage Story',
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(
                  'Highlights on regional preservation traditions',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                value: _storyAlerts,
                activeThumbColor: AppColors.antiqueGold,
                activeTrackColor: AppColors.forestGreen,
                onChanged: !_loaded
                    ? null
                    : (bool value) {
                        setState(() => _storyAlerts = value);
                        _savePreference(_storyAlertsKey, value);
                      },
              ),
              SwitchListTile(
                secondary: Icon(Icons.wb_sunny_outlined, color: colors.primary),
                title: Text(
                  'Seasonal Reminders',
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(
                  'Ideal windows for sun-drying, pickling & fermenting',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                value: _seasonalReminders,
                activeThumbColor: AppColors.antiqueGold,
                activeTrackColor: AppColors.forestGreen,
                onChanged: !_loaded
                    ? null
                    : (bool value) {
                        setState(() => _seasonalReminders = value);
                        _savePreference(_seasonalRemindersKey, value);
                      },
              ),
              SwitchListTile(
                secondary: Icon(Icons.checklist_outlined, color: colors.primary),
                title: Text(
                  'Preservation Tips',
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(
                  'Beginner safety reminders & pantry care advice',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                value: _guideTips,
                activeThumbColor: AppColors.antiqueGold,
                activeTrackColor: AppColors.forestGreen,
                onChanged: !_loaded
                    ? null
                    : (bool value) {
                        setState(() => _guideTips = value);
                        _savePreference(_guideTipsKey, value);
                      },
              ),
            ],
            colors,
          ),

          // Account Settings
          _sectionLabel('Account Settings'),
          _cardGroup(
            <Widget>[
              _navTile(
                icon: Icons.lock_reset_outlined,
                title: 'Change / Reset Password',
                subtitle: 'Update credentials for ${user?.email ?? 'your account'}',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ForgotPasswordScreen(
                        initialEmail: user?.email ?? '',
                      ),
                    ),
                  );
                },
                theme: theme,
                colors: colors,
              ),
              _navTile(
                icon: Icons.verified_user_outlined,
                title: 'Security Summary',
                subtitle: 'Salted HMAC-SHA256 hashing & expiring sessions',
                onTap: () => _showDocumentDialog(
                  title: 'Account Security',
                  icon: Icons.verified_user_outlined,
                  paragraphs: const <String>[
                    'Preserva never stores plain-text passwords or hardcoded login credentials.',
                    'Every account uses a unique 32-byte cryptographically random salt with 12,000 rounds of HMAC-SHA256 key stretching and constant-time verification.',
                    'Signed-in sessions use opaque random tokens with 30-day expiration, automatically revoked on logout or password reset.',
                  ],
                ),
                theme: theme,
                colors: colors,
              ),
              _navTile(
                icon: Icons.logout_outlined,
                iconColor: colors.error,
                title: 'Sign Out',
                subtitle: 'End your active session on this device',
                onTap: _confirmLogout,
                theme: theme,
                colors: colors,
              ),
            ],
            colors,
          ),

          // Help & Support
          _sectionLabel('Help & Support'),
          _cardGroup(
            <Widget>[
              _navTile(
                icon: Icons.help_outline_rounded,
                title: 'Frequently Asked Questions',
                subtitle: 'Offline data, custom recipes & food safety tips',
                onTap: () => _showDocumentDialog(
                  title: 'Help & FAQ',
                  icon: Icons.help_outline_rounded,
                  paragraphs: const <String>[
                    'Where is my data stored? All accounts, saved favourites, and custom family recipes are stored locally on your device for offline-first access.',
                    'How do I add a family recipe? Tap the RECORD button on Home or Explore to save your own method with ingredients, steps, and safety notes.',
                    'Why are safety notes highlighted? Traditional preservation requires careful salt, acidity, drying, or temperature control to prevent spoilage.',
                    'Forgot your password? Use "Change / Reset Password" above or "Forgot password?" on the Sign In screen.',
                  ],
                ),
                theme: theme,
                colors: colors,
              ),
              _navTile(
                icon: Icons.support_agent_outlined,
                title: 'Contact Support',
                subtitle: 'support@preserva.app',
                onTap: () => _showDocumentDialog(
                  title: 'Contact Support',
                  icon: Icons.support_agent_outlined,
                  paragraphs: const <String>[
                    'Have feedback, a regional preservation tradition to suggest, or a question about using Preserva?',
                    'Email us at: support@preserva.app',
                    'Please include your app version (1.0.0) so we can help you quickly.',
                  ],
                ),
                theme: theme,
                colors: colors,
              ),
            ],
            colors,
          ),

          // Legal & App Information
          _sectionLabel('Legal & App Information'),
          _cardGroup(
            <Widget>[
              _navTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                subtitle: 'Offline-first design & zero third-party tracking',
                onTap: () => _showDocumentDialog(
                  title: 'Privacy Policy',
                  icon: Icons.privacy_tip_outlined,
                  paragraphs: const <String>[
                    'Preserva respects your privacy. This version of the app operates offline-first and stores your profile, favourites, preferences, and custom recipes locally on your device.',
                    'We do not sell personal information, run advertising trackers, or transmit your password anywhere.',
                    'Passwords are stored solely as salted, stretched cryptographic hashes. You may clear your session anytime by signing out.',
                  ],
                ),
                theme: theme,
                colors: colors,
              ),
              _navTile(
                icon: Icons.description_outlined,
                title: 'Terms & Conditions',
                subtitle: 'Usage guidelines & food preservation disclaimer',
                onTap: () => _showDocumentDialog(
                  title: 'Terms & Conditions',
                  icon: Icons.description_outlined,
                  paragraphs: const <String>[
                    'Preserva is provided as an educational and cultural archive celebrating traditional food preservation practices.',
                    'Food Safety Disclaimer: Always follow tested, up-to-date food safety guidelines (salt percentages, acidity, temperature, and hygiene) when preparing preserved foods. Discard any food showing mold, foul odor, or damaged seals.',
                    'Custom entries you create remain your personal collection stored on your device.',
                  ],
                ),
                theme: theme,
                colors: colors,
              ),
              _navTile(
                icon: Icons.info_outline_rounded,
                title: 'App Information',
                subtitle: 'Preserva v1.0.0 (Build 1)',
                onTap: () => _showDocumentDialog(
                  title: 'About Preserva',
                  icon: Icons.info_outline_rounded,
                  paragraphs: const <String>[
                    'Preserva — The Art of Preserving Heritage',
                    'Version: 1.0.0+1',
                    'A living ledger dedicated to documenting historic food preservation techniques, regional culinary wisdom, and family traditions worldwide.',
                  ],
                ),
                theme: theme,
                colors: colors,
              ),
            ],
            colors,
          ),

          const SizedBox(height: AppSpacing.xl),
          const ArchivalRule(color: AppColors.antiqueGold),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: PreservaLogo(
              emblemSize: 40,
              fontSize: 16,
              horizontal: true,
              inverted: theme.brightness == Brightness.dark,
            ),
          ),
        ],
      ),
    );
  }
}
