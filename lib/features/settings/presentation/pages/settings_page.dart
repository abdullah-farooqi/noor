import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:noor/features/calendar/presentation/widgets/calendar_settings_card.dart';
import 'package:noor/features/notifications/domain/repositories/notification_repository.dart';
import 'package:noor/core/constants/prayer_constants.dart';
import 'package:noor/core/platform/battery_optimization_helper.dart';
import 'package:noor/features/notifications/presentation/widgets/keep_awake_tile.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/platform/prayer_gate_platform.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/utils/user_profile_helper.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/prayer_gate/domain/utils/blocked_apps_codec.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  void _autoSave(SettingsEntity updated) {
    HapticsHelper.lightImpact();
    context.read<SettingsBloc>().add(SaveSettingsEvent(updated));
  }

  void _confirmSignOut() {
    HapticsHelper.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Sign Out?',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Your prayer data stays on this device. Sign back in with the same account to keep it. Signing in with a different account deletes it.',
            style: TextStyle(color: AppColors.primary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.missedState),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<AuthBloc>().add(AuthSignOutRequested());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                minimumSize: const Size(100, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteData({bool account = false}) {
    HapticsHelper.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            account ? 'Delete Account?' : 'Delete All Data?',
            style: TextStyle(
              color: AppColors.error,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            account
                ? 'This permanently deletes your account and every prayer, Qaza item and setting on this phone. This cannot be undone.'
                : 'This will permanently delete all your logged prayers, your Qaza ledger items, settings, and reset the app. This action cannot be undone.',
            style: TextStyle(color: AppColors.primary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.missedState),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<SettingsBloc>().add(
                  ClearAllDataEvent(deleteAccount: account),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onPrimary,
                minimumSize: const Size(100, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final calcMethods = {
      1: 'University of Islamic Sciences, Karachi',
      2: 'Islamic Society of North America (ISNA)',
      3: 'Muslim World League (MWL)',
      4: 'Umm Al-Qura University, Makkah',
      5: 'Egyptian General Authority of Survey',
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'SETTINGS',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: false,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            context.go('/auth/welcome');
          } else if (state is AuthAuthenticated || state is AuthGuest) {
            context.read<SettingsBloc>().add(LoadSettings());
          }
        },
        child: BlocConsumer<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state.status == SettingsBlocStatus.cleared) {
              // The AuthBloc listener above routes to welcome.
              context.read<AuthBloc>().add(AuthSignOutRequested());
            }
            if (state.status == SettingsBlocStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'An error occurred'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == SettingsBlocStatus.loading &&
                state.settings == null) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final settings = state.settings ?? SettingsEntity.empty();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenEdge,
                vertical: AppSpacing.standard,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Profile Section Navigation Card
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) {
                      final displayName = UserProfileHelper.displayName(
                        settings,
                        authState,
                      );
                      final subtitle = UserProfileHelper.subtitle(
                        settings,
                        authState,
                      );

                      return Card(
                        color: AppColors.surfaceVariant,
                        elevation: 0,
                        shape: AppShapes.card,
                        child: InkWell(
                          onTap: () {
                            HapticsHelper.selectionClick();
                            context.push('/profile');
                          },
                          borderRadius:
                              AppShapes.card.borderRadius as BorderRadius,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.standard),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.standard),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: AppColors.missedState,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColors.missedState,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.standard),

                  // 2. Calculation Settings
                  Card(
                    color: AppColors.surfaceVariant,
                    elevation: 0,
                    shape: AppShapes.card,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.standard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Calculation Methods',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: settings.madhab,
                            decoration: const InputDecoration(
                              labelText: 'Madhab (Asr School)',
                            ),
                            dropdownColor: AppColors.surface,
                            items: const [
                              DropdownMenuItem(
                                value: 'HANAFI',
                                child: Text('Hanafi (Later Asr)'),
                              ),
                              DropdownMenuItem(
                                value: 'SHAFI',
                                child: Text('Shafi / Maliki / Hanbali'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                _autoSave(settings.copyWith(madhab: val));
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.tight),
                          DropdownButtonFormField<int>(
                            value: settings.calculationMethod,
                            decoration: const InputDecoration(
                              labelText: 'Calculation Method',
                            ),
                            dropdownColor: AppColors.surface,
                            isExpanded: true,
                            items: calcMethods.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(
                                      e.value,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                _autoSave(
                                  settings.copyWith(calculationMethod: val),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.standard),

                  // 3. Daily Goal Slider
                  Card(
                    color: AppColors.surfaceVariant,
                    elevation: 0,
                    shape: AppShapes.card,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.standard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Daily Recovery Goal',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.micro),
                          Text(
                            'Target number of Qaza prayers to complete each day.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.missedState),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          Slider(
                            value: settings.dailyQazaGoal.toDouble().clamp(
                              1.0,
                              5.0,
                            ),
                            min: 1,
                            max: 5,
                            divisions: 4,
                            label: '${settings.dailyQazaGoal} prayer(s)',
                            activeColor: AppColors.primary,
                            inactiveColor: AppColors.outline.withValues(
                              alpha: 0.3,
                            ),
                            onChanged: (val) {
                              HapticsHelper.selectionClick();
                              context.read<SettingsBloc>().add(
                                SaveSettingsEvent(
                                  settings.copyWith(dailyQazaGoal: val.round()),
                                ),
                              );
                            },
                          ),
                          Center(
                            child: Text(
                              '${settings.dailyQazaGoal} prayer(s) / day',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.standard),

                  // 4. Notifications & Appearance Settings
                  Card(
                    color: AppColors.surfaceVariant,
                    elevation: 0,
                    shape: AppShapes.card,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.standard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Preferences',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          SwitchListTile(
                            title: const Text(
                              'Enable Notifications',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'Receive reminders when it is time to pray.',
                            ),
                            value: settings.notificationsEnabled,
                            activeColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (val) {
                              _autoSave(
                                settings.copyWith(notificationsEnabled: val),
                              );
                            },
                          ),
                          if (Platform.isAndroid) const KeepAwakeTile(),
                          if (Platform.isAndroid)
                            ListTile(
                              title: const Text(
                                'Battery settings',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: const Text(
                                'Let Nūr run in the background.',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              contentPadding: EdgeInsets.zero,
                              onTap: BatteryOptimizationHelper
                                  .openBatteryOptimizationSettings,
                            ),
                          SwitchListTile(
                            title: const Text(
                              'Qaza Reminders',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'A morning reminder for your make-up prayers.',
                            ),
                            value: settings.enableQazaReminders,
                            activeColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                            onChanged: settings.notificationsEnabled
                                ? (val) => _autoSave(
                                    settings.copyWith(enableQazaReminders: val),
                                  )
                                : null,
                          ),
                          SwitchListTile(
                            title: const Text(
                              'Show Streaks',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'Days in a row you logged a prayer, shown on the home screen.',
                            ),
                            value: settings.streaksVisible,
                            activeColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (val) {
                              _autoSave(settings.copyWith(streaksVisible: val));
                            },
                          ),
                          SwitchListTile(
                            title: const Text(
                              'Prayer Gate',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: const Text(
                              'Show a gentle reminder in Nūr during an open prayer window.',
                            ),
                            value: settings.prayerGateEnabled,
                            activeColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (val) {
                              _autoSave(
                                settings.copyWith(prayerGateEnabled: val),
                              );
                            },
                          ),
                          if (Platform.isAndroid &&
                              settings.prayerGateEnabled) ...[
                            const Divider(height: 24),
                            _PrayerGateTier3Section(
                              settings: settings,
                              onSave: _autoSave,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.standard),

                  _AdhanCard(settings: settings, onSave: _autoSave),
                  const SizedBox(height: AppSpacing.standard),

                  CalendarSettingsCard(settings: settings, onSave: _autoSave),
                  const SizedBox(height: AppSpacing.standard),

                  // Account Card
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) {
                      final isGuest = authState is AuthGuest;
                      final isAuthenticated = authState is AuthAuthenticated;
                      final isSigningOut = authState is AuthLoading;

                      if (!isGuest && !isAuthenticated && !isSigningOut) {
                        return const SizedBox.shrink();
                      }

                      return Card(
                        color: AppColors.surfaceVariant,
                        elevation: 0,
                        shape: AppShapes.card,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.standard),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Account',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: AppSpacing.tight),
                              if (isGuest)
                                Text(
                                  'You are browsing as a guest. Your prayer data stays on this phone.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.missedState),
                                )
                              else if (isAuthenticated) ...[
                                Text(
                                  UserProfileHelper.accountStatusLabel(
                                    authState,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  UserProfileHelper.accountEmail(
                                        settings,
                                        authState,
                                      ) ??
                                      'Signed in',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.missedState),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.standard),
                              if (isGuest)
                                OutlinedButton.icon(
                                  onPressed: () {
                                    HapticsHelper.lightImpact();
                                    context.push('/auth/sign-in');
                                  },
                                  icon: const Icon(
                                    Icons.login_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Sign In / Create Account'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: BorderSide(color: AppColors.primary),
                                    minimumSize: const Size(
                                      double.infinity,
                                      48,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                )
                              else
                                ElevatedButton.icon(
                                  onPressed: isSigningOut
                                      ? null
                                      : _confirmSignOut,
                                  icon: isSigningOut
                                      ? SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.onPrimary,
                                          ),
                                        )
                                      : Icon(
                                          Icons.logout_rounded,
                                          color: AppColors.onPrimary,
                                          size: 18,
                                        ),
                                  label: Text(
                                    isSigningOut
                                        ? 'Signing out...'
                                        : 'Sign Out',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.onPrimary,
                                    minimumSize: const Size(
                                      double.infinity,
                                      48,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              if (isAuthenticated)
                                TextButton(
                                  onPressed: () =>
                                      _confirmDeleteData(account: true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                    minimumSize: const Size(
                                      double.infinity,
                                      48,
                                    ),
                                  ),
                                  child: const Text('Delete account'),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.standard),

                  // 5. About & Disclaimer & Danger Zone
                  Card(
                    color: AppColors.surfaceVariant,
                    elevation: 0,
                    shape: AppShapes.card,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.standard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'About Nūr',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          Text(
                            'Nūr is designed as a compassionate tool for self-reflection and establishing consistency. For formal religious rulings and details on Qaza prayers, please consult trusted scholars.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.missedState,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          Divider(color: AppColors.outline),
                          const SizedBox(height: AppSpacing.standard),
                          ElevatedButton.icon(
                            onPressed: _confirmDeleteData,
                            icon: Icon(
                              Icons.delete_forever_rounded,
                              color: AppColors.onPrimary,
                              size: 20,
                            ),
                            label: const Text(
                              'Delete All Data',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: AppColors.onPrimary,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.section),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PrayerGateTier3Section extends StatefulWidget {
  final SettingsEntity settings;
  final ValueChanged<SettingsEntity> onSave;

  const _PrayerGateTier3Section({required this.settings, required this.onSave});

  @override
  State<_PrayerGateTier3Section> createState() =>
      _PrayerGateTier3SectionState();
}

class _PrayerGateTier3SectionState extends State<_PrayerGateTier3Section>
    with WidgetsBindingObserver {
  final PrayerGatePlatform _platform = getIt<PrayerGatePlatform>();
  bool _overlayAllowed = false;
  bool _usageAllowed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<void> _refreshPermissions() async {
    final overlay = await _platform.checkOverlayPermission();
    final usage = await _platform.checkUsageStatsPermission();
    if (!mounted) return;
    setState(() {
      _overlayAllowed = overlay;
      _usageAllowed = usage;
    });

    final granted = overlay && usage;
    if (granted != widget.settings.systemOverlayPermissionGranted) {
      widget.onSave(
        widget.settings.copyWith(systemOverlayPermissionGranted: granted),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final blockedCount = parseBlockedAppPackages(
      widget.settings.blockedAppPackagesJson,
    ).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: const Text(
            'Block other apps (Android)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text(
            'Show a reminder over selected apps during prayer time.',
          ),
          value: widget.settings.systemOverlayEnabled,
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
          onChanged: (val) {
            widget.onSave(widget.settings.copyWith(systemOverlayEnabled: val));
          },
        ),
        if (widget.settings.systemOverlayEnabled) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Blocked apps'),
            subtitle: Text(
              blockedCount == 0
                  ? 'No apps selected'
                  : '$blockedCount app${blockedCount == 1 ? '' : 's'} selected',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              HapticsHelper.lightImpact();
              context.push('/settings/blocked-apps');
            },
          ),
          _PermissionRow(
            label: 'Draw over other apps',
            granted: _overlayAllowed,
            onEnable: () async {
              HapticsHelper.lightImpact();
              await _platform.requestOverlayPermission();
            },
          ),
          _PermissionRow(
            label: 'App usage access',
            granted: _usageAllowed,
            onEnable: () async {
              HapticsHelper.lightImpact();
              await _platform.requestUsageStatsPermission();
            },
          ),
        ],
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final String label;
  final bool granted;
  final VoidCallback onEnable;

  const _PermissionRow({
    required this.label,
    required this.granted,
    required this.onEnable,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle : Icons.error_outline,
            color: granted ? AppColors.primary : AppColors.secondary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.missedState),
            ),
          ),
          if (!granted)
            TextButton(
              onPressed: onEnable,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(64, 48),
              ),
              child: const Text('Enable'),
            ),
        ],
      ),
    );
  }
}

class _AdhanCard extends StatelessWidget {
  const _AdhanCard({required this.settings, required this.onSave});

  final SettingsEntity settings;
  final void Function(SettingsEntity) onSave;

  Future<void> _test(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await getIt<NotificationRepository>().scheduleAdhan(
      id: _testAdhanId,
      prayer: PrayerName.dhuhr,
      scheduledTime: DateTime.now().add(const Duration(seconds: 5)),
      exact: settings.exactAlarmPermitted,
      sound: settings.adhanSound,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.isLeft()
              ? 'Could not set the test adhan.'
              : 'Test adhan in 5 seconds. Press "Stop adhan" to silence it.',
        ),
      ),
    );
  }

  static const _adhanChannel = MethodChannel('noor/adhan');

  Future<void> _pickSound(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Null means the user backed out; empty means the phone's default.
      final picked = await _adhanChannel.invokeMethod<String>('pickSound', {
        'current': settings.adhanSound,
      });
      if (picked != null) onSave(settings.copyWith(adhanSound: picked));
    } on PlatformException catch (e) {
      debugPrint('Adhan sound picker failed: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the sound list.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = settings.notificationsEnabled;
    return Card(
      color: AppColors.surfaceVariant,
      elevation: 0,
      shape: AppShapes.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.standard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Adhan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.micro),
            Text(
              enabled
                  ? 'Rings with your alarm sound at prayer time. Stop it from '
                        'the notification. It ends by itself after 3 minutes.'
                  : 'Turn on notifications to use the adhan.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.missedState),
            ),
            for (final prayer in PrayerName.values)
              SwitchListTile(
                title: Text(prayer.displayName),
                value: enabled && settings.adhanOn(prayer),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: enabled
                    ? (on) => onSave(settings.withAdhan(prayer, on))
                    : null,
              ),
            if (Platform.isAndroid) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Adhan sound'),
                subtitle: Text(
                  settings.adhanSound.isEmpty
                      ? 'Phone alarm sound. To use a recording, put it in the '
                            'Alarms folder, then choose it here.'
                      : 'Your chosen sound',
                ),
                trailing: const Icon(Icons.chevron_right),
                enabled: enabled,
                onTap: () => _pickSound(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Adhan volume'),
                subtitle: const Text('Uses your phone\'s alarm volume.'),
                trailing: const Icon(Icons.volume_up_outlined),
                onTap: () => _adhanChannel.invokeMethod<void>('showVolume'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Allow full-screen alarm'),
                subtitle: const Text(
                  'Android 14 and later ask before showing it over the lock '
                  'screen.',
                ),
                trailing: const Icon(Icons.fullscreen),
                onTap: () => getIt<FlutterLocalNotificationsPlugin>()
                    .resolvePlatformSpecificImplementation<
                      AndroidFlutterLocalNotificationsPlugin
                    >()
                    ?.requestFullScreenIntentPermission(),
              ),
            ],
            OutlinedButton.icon(
              onPressed: enabled ? () => _test(context) : null,
              icon: const Icon(Icons.volume_up_outlined),
              label: const Text('Play a test adhan'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outside the epochDay*10 range used by scheduled prayers.
const int _testAdhanId = 92000;
