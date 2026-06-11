import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKeyProfile = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  bool _initialized = false;

  void _saveProfile(SettingsEntity current) {
    if (!_formKeyProfile.currentState!.validate()) return;
    HapticsHelper.mediumImpact();

    final updated = current.copyWith(
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      city: _cityController.text.trim(),
      country: _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim(),
    );

    context.read<SettingsBloc>().add(SaveSettingsEvent(updated));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile settings saved successfully'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _autoSave(SettingsEntity updated) {
    HapticsHelper.lightImpact();
    context.read<SettingsBloc>().add(SaveSettingsEvent(updated));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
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
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state.status == SettingsBlocStatus.success &&
              state.settings != null &&
              !_initialized) {
            final s = state.settings!;
            _nameController.text = s.name ?? '';
            _cityController.text = s.city;
            _countryController.text = s.country ?? '';
            setState(() {
              _initialized = true;
            });
          }
        },
        builder: (context, state) {
          if (state.status == SettingsBlocStatus.loading && !_initialized) {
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
                // Profile Form
                Form(
                  key: _formKeyProfile,
                  child: Card(
                    color: AppColors.surfaceVariant,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.standard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'User Profile',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Name',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.tight),
                          TextFormField(
                            controller: _cityController,
                            decoration: const InputDecoration(
                              labelText: 'City',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'City cannot be empty';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.tight),
                          TextFormField(
                            controller: _countryController,
                            decoration: const InputDecoration(
                              labelText: 'Country',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                          ElevatedButton(
                            onPressed: () => _saveProfile(settings),
                            child: const Text('Save Profile'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.standard),

                // Calculation Settings
                Card(
                  color: AppColors.surfaceVariant,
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
                          style: Theme.of(context).textTheme.titleMedium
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

                // Daily Goal Slider
                Card(
                  color: AppColors.surfaceVariant,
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
                          value: settings.dailyQazaGoal.toDouble(),
                          min: 1,
                          max: 5,
                          divisions: 4,
                          label: '${settings.dailyQazaGoal} prayer(s)',
                          activeColor: AppColors.primary,
                          inactiveColor: AppColors.surface,
                          onChanged: (val) {
                            HapticsHelper.selectionClick();
                            setState(() {
                              context.read<SettingsBloc>().add(
                                SaveSettingsEvent(
                                  settings.copyWith(dailyQazaGoal: val.round()),
                                ),
                              );
                            });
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

                // Application Settings
                Card(
                  color: AppColors.surfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.standard),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Notifications & Badges',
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
                            'Receive alert reminders when it is time to pray.',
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
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
