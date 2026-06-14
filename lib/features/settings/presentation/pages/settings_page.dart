import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/core/utils/user_profile_helper.dart';
import 'package:noor/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:noor/features/auth/presentation/bloc/auth_event.dart';
import 'package:noor/features/auth/presentation/bloc/auth_state.dart';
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
          title: const Text(
            'Sign Out?',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Your prayer data is saved locally on this device and will not be affected. You can sign back in any time.',
            style: TextStyle(color: AppColors.primary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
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
                foregroundColor: Colors.white,
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteData() {
    HapticsHelper.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Delete All Data?',
            style: TextStyle(
              color: AppColors.error,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'This will permanently delete all your logged prayers, your Qaza ledger items, settings, and reset the app. This action cannot be undone.',
            style: TextStyle(color: AppColors.primary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.missedState),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<SettingsBloc>().add(ClearAllDataEvent());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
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
          if (state.status == SettingsBlocStatus.success &&
              state.settings == null) {
            // Data cleared successfully -> redirect to onboarding/splash
            context.go('/');
          }
          if (state.status == SettingsBlocStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'An error occurred'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == SettingsBlocStatus.loading &&
              state.settings == null) {
            return const Center(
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
                    final displayName =
                        UserProfileHelper.displayName(settings, authState);
                    final subtitle =
                        UserProfileHelper.subtitle(settings, authState);

                    return Card(
                      color: AppColors.surfaceVariant,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: () {
                          HapticsHelper.selectionClick();
                          context.push('/profile');
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.standard),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.standard),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                          ?.copyWith(color: AppColors.missedState),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.standard),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Calculation Methods',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.standard),
                        DropdownButtonFormField<String>(
                          value: settings.madhab,
                          decoration: const InputDecoration(
                            labelText: 'Madhab (Asr School)',
                          ),
                          dropdownColor: AppColors.surfaceVariant,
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
                          dropdownColor: AppColors.surfaceVariant,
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.standard),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Daily Recovery Goal',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.micro),
                        Text(
                          'Target number of Qaza prayers to complete each day.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.missedState),
                        ),
                        const SizedBox(height: AppSpacing.standard),
                        Slider(
                          value: settings.dailyQazaGoal.toDouble().clamp(1.0, 5.0),
                          min: 1,
                          max: 5,
                          divisions: 4,
                          label: '${settings.dailyQazaGoal} prayer(s)',
                          activeColor: AppColors.primary,
                          inactiveColor: AppColors.surface,
                          onChanged: (val) {
                            HapticsHelper.selectionClick();
                            context.read<SettingsBloc>().add(
                                  SaveSettingsEvent(
                                    settings.copyWith(
                                        dailyQazaGoal: val.round()),
                                  ),
                                );
                          },
                        ),
                        Center(
                          child: Text(
                            '${settings.dailyQazaGoal} prayer(s) / day',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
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

                // Adhan Alarm Settings Card
                Card(
                  color: AppColors.surfaceVariant,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () {
                      HapticsHelper.selectionClick();
                      context.push('/settings/adhan');
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.standard),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.alarm_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.standard),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Adhan Alarm Settings',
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
                                  'Configure ringtones, volumes, and snooze settings',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppColors.missedState),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.missedState,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.standard),

                // 4. Notifications & Appearance Settings
                Card(
                  color: AppColors.surfaceVariant,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.standard),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Preferences',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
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
                        SwitchListTile(
                          title: const Text(
                            'Show Streaks',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Text(
                            'Track consecutive daily prayer completion streaks.',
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
                            _autoSave(settings.copyWith(prayerGateEnabled: val));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.standard),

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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.standard),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Account',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.tight),
                            if (isGuest)
                              Text(
                                'You are browsing as a guest. Sign in to sync your profile.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.missedState),
                              )
                            else if (isAuthenticated) ...[
                              Text(
                                UserProfileHelper.accountStatusLabel(authState),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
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
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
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
                                icon: const Icon(Icons.login_rounded, size: 18),
                                label: const Text('Sign In / Create Account'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(color: AppColors.primary),
                                  minimumSize: const Size(double.infinity, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              )
                            else
                              ElevatedButton.icon(
                                onPressed: isSigningOut ? null : _confirmSignOut,
                                icon: isSigningOut
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.logout_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                label: Text(
                                  isSigningOut ? 'Signing out...' : 'Sign Out',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.standard),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'About Nūr',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.standard),
                        Text(
                          'Nūr is designed as a compassionate tool for self-reflection and establishing consistency. For formal religious rulings and details on Qaza prayers, please consult trusted scholars.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: AppColors.missedState,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.standard),
                        const Divider(color: Colors.black12),
                        const SizedBox(height: AppSpacing.standard),
                        ElevatedButton.icon(
                          onPressed: _confirmDeleteData,
                          icon: const Icon(Icons.delete_forever_rounded,
                              color: Colors.white, size: 20),
                          label: const Text(
                            'Delete All Data',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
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
