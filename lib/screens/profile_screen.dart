import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validation.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/entry_card.dart';
import '../widgets/preserva_brand.dart';
import 'add_entry_screen.dart';
import 'entry_detail_screen.dart';
import 'settings_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  static const String routeName = '/profile';

  const ProfileScreen({
    super.key,
    this.onOpenExplore,
    this.onOpenFavorites,
  });

  final VoidCallback? onOpenExplore;
  final VoidCallback? onOpenFavorites;

  String _initials(String? name) {
    final String trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) {
      return 'P';
    }
    final List<String> parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _formatMemberSince(String rawIso) {
    if (rawIso.isEmpty) {
      return 'Active Member';
    }
    final DateTime? parsed = DateTime.tryParse(rawIso);
    if (parsed == null) {
      return 'Active Member';
    }
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
  }

  Future<void> _openEditProfile(BuildContext context, AuthUser user) async {
    final bool? updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      builder: (_) => _EditProfileSheet(user: user),
    );

    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile details updated.'),
        ),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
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

    if (confirmed != true || !context.mounted) {
      return;
    }

    await context.read<AuthProvider>().logout();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      WelcomeScreen.routeName,
      (Route<dynamic> route) => false,
    );
  }

  Widget _statCard(
    String label,
    int count,
    IconData icon,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.antiqueGold.withValues(alpha: 0.48),
          ),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 18, color: AppColors.terracotta),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '$count',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSmall.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 9,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.antiqueGoldMuted),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label.toUpperCase(),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
                    fontSize: 9.5,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required ThemeData theme,
    required ColorScheme colors,
    Color? iconColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: (iconColor ?? AppColors.forestGreen).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            icon,
            size: 20,
            color: iconColor ?? colors.primary,
          ),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AuthUser? user = context.watch<AuthProvider>().currentUser;
    final EntriesProvider entries = context.watch<EntriesProvider>();

    final List<PreservationEntry> savedFoods = entries.favorites;
    final int totalEntries = entries.entries.length;
    final int savedCount = savedFoods.length;
    final int customCount = entries.entries
        .where((PreservationEntry entry) => entries.isCustomEntry(entry.id))
        .length;

    return Scaffold(
      body: Column(
        children: <Widget>[
          // Branded Forest Green Profile Masthead
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.forestGreen,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.antiqueGold,
                  width: 1.4,
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: PreservaLogo(
                            emblemSize: 40,
                            fontSize: 18,
                            horizontal: true,
                            inverted: true,
                          ),
                        ),
                        if (user != null)
                          IconButton(
                            tooltip: 'Edit Profile',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.antiqueGold,
                            ),
                            onPressed: () => _openEditProfile(context, user),
                          ),
                        IconButton(
                          tooltip: 'Settings',
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: AppColors.cream,
                          ),
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed(SettingsScreen.routeName);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Profile picture placeholder with edit badge
                    GestureDetector(
                      onTap: user == null
                          ? null
                          : () => _openEditProfile(context, user),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: AppColors.forestGreenDeep,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.antiqueGold,
                                width: 2.2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initials(user?.name),
                              style: theme.textTheme.headlineLarge?.copyWith(
                                color: AppColors.antiqueGold,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.terracotta,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.warmIvory,
                                  width: 1.8,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: AppColors.warmIvory,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      user?.name ?? 'Preserva Archivist',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.warmIvory,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? 'Signed in locally',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.85),
                      ),
                    ),
                    if ((user?.bio ?? '').isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Text(
                          user!.bio,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.warmIvory.withValues(alpha: 0.82),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    if (user != null)
                      OutlinedButton.icon(
                        onPressed: () => _openEditProfile(context, user),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('EDIT PROFILE'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.antiqueGold,
                          side: BorderSide(
                            color: AppColors.antiqueGold.withValues(alpha: 0.7),
                          ),
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: 6,
                          ),
                          textStyle: AppTextStyles.labelSmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxxl + AppSpacing.xl,
              ),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _statCard(
                      'Saved Foods',
                      savedCount,
                      Icons.favorite_border,
                      theme,
                      colors,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _statCard(
                      'Custom Notes',
                      customCount,
                      Icons.edit_note_outlined,
                      theme,
                      colors,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _statCard(
                      'Total Archive',
                      totalEntries,
                      Icons.menu_book_outlined,
                      theme,
                      colors,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Account Information
                const ArchivalKicker(
                  text: 'Account Information',
                  color: AppColors.terracotta,
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.antiqueGold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      _infoRow(
                        icon: Icons.person_outline,
                        label: 'Full Name',
                        value: user?.name ?? 'Preserva Archivist',
                        theme: theme,
                        colors: colors,
                      ),
                      const Divider(height: AppSpacing.md),
                      _infoRow(
                        icon: Icons.email_outlined,
                        label: 'Email Address',
                        value: user?.email ?? 'Not set',
                        theme: theme,
                        colors: colors,
                      ),
                      const Divider(height: AppSpacing.md),
                      _infoRow(
                        icon: Icons.public,
                        label: 'Heritage Region',
                        value: (user?.region ?? '').isEmpty
                            ? 'Not specified — tap Edit Profile to add'
                            : user!.region,
                        theme: theme,
                        colors: colors,
                      ),
                      const Divider(height: AppSpacing.md),
                      _infoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Member Since',
                        value: _formatMemberSince(user?.createdAt ?? ''),
                        theme: theme,
                        colors: colors,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Saved Foods preview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const ArchivalKicker(
                      text: 'Saved Foods',
                      color: AppColors.terracotta,
                    ),
                    if (savedFoods.isNotEmpty)
                      TextButton(
                        onPressed: () => onOpenFavorites?.call(),
                        child: const Text('See all'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (savedFoods.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'No saved foods yet. Tap the bookmark on any tradition to keep it here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton.icon(
                          onPressed: () => onOpenExplore?.call(),
                          icon: const Icon(Icons.explore_outlined, size: 18),
                          label: const Text('Explore Traditions'),
                        ),
                      ],
                    ),
                  )
                else
                  for (final PreservationEntry entry in savedFoods.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: EntryCard(
                        key: ValueKey<String>('profile-saved-${entry.id}'),
                        entry: entry,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            EntryDetailScreen.routeName,
                            arguments: EntryDetailArguments(
                              entry: entry,
                              isFavorite: true,
                            ),
                          );
                        },
                      ),
                    ),

                const SizedBox(height: AppSpacing.xl),
                const ArchivalKicker(
                  text: 'Quick Actions',
                  color: AppColors.antiqueGoldMuted,
                ),
                const SizedBox(height: AppSpacing.sm),
                _actionTile(
                  icon: Icons.add_circle_outline,
                  title: 'Record a Family Method',
                  subtitle: 'Add your own heritage preservation guide',
                  iconColor: AppColors.terracotta,
                  onTap: () {
                    Navigator.of(context).pushNamed(AddEntryScreen.routeName);
                  },
                  theme: theme,
                  colors: colors,
                ),
                _actionTile(
                  icon: Icons.explore_outlined,
                  title: 'Explore Full Archive',
                  subtitle: 'Browse and filter every preservation method',
                  onTap: () => onOpenExplore?.call(),
                  theme: theme,
                  colors: colors,
                ),
                _actionTile(
                  icon: Icons.settings_outlined,
                  title: 'Settings & Support',
                  subtitle: 'Notifications, privacy policy, terms & account',
                  onTap: () {
                    Navigator.of(context).pushNamed(SettingsScreen.routeName);
                  },
                  theme: theme,
                  colors: colors,
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout_outlined),
                  label: const Text('SIGN OUT'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.error,
                    side: BorderSide(color: colors.error),
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.user});

  final AuthUser user;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _regionController;
  late final TextEditingController _bioController;

  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _regionController = TextEditingController(text: widget.user.region);
    _bioController = TextEditingController(text: widget.user.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regionController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    setState(() {
      _errorText = null;
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await context.read<AuthProvider>().updateProfile(
            name: _nameController.text.trim(),
            region: _regionController.text.trim(),
            bio: _bioController.text.trim(),
          );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorText = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const ArchivalKicker(
                text: 'Member Ledger',
                color: AppColors.terracotta,
              ),
              const SizedBox(height: 4),
              Text(
                'Edit Profile Details',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_errorText != null) ...<Widget>[
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              AppTextField(
                label: 'Full Name',
                controller: _nameController,
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                validator: Validation.name,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Heritage Region',
                controller: _regionController,
                hint: 'e.g. Tamil Nadu, Kerala, Alsace',
                icon: Icons.public,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Short Bio',
                controller: _bioController,
                hint: 'Favorite preservation traditions or family recipes',
                icon: Icons.edit_note_outlined,
                maxLines: 3,
                minLines: 2,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _isSaving ? 'Saving...' : 'Save Changes',
                onPressed: _isSaving ? null : _save,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.text,
                onPressed:
                    _isSaving ? null : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
