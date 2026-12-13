import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/services/location_service.dart';
import 'package:noor/core/providers/prayer_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  bool _initialized = false;
  bool _saving = false;
  bool _useGPS = true;

  @override
  void initState() {
    super.initState();
    _checkLocationMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrayerProvider>().addListener(_onPrayerProviderChanged);
    });
  }

  void _onPrayerProviderChanged() {
    if (!mounted || !_useGPS || !_initialized) return;
    final provider = context.read<PrayerProvider>();
    if (provider.currentCity.isNotEmpty) {
      _cityController.text = provider.currentCity;
    }
    if (provider.currentCountry.isNotEmpty) {
      _countryController.text = provider.currentCountry;
    }
  }

  Future<void> _checkLocationMode() async {
    final isManual = await getIt<LocationService>().isManualOverrideActive();
    if (mounted) {
      setState(() {
        _useGPS = !isManual;
      });
    }
  }

  @override
  void dispose() {
    try {
      context.read<PrayerProvider>().removeListener(_onPrayerProviderChanged);
    } catch (_) {}
    _nameController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _save(SettingsEntity current) async {
    if (!_formKey.currentState!.validate()) return;
    HapticsHelper.mediumImpact();
    setState(() => _saving = true);

    try {
      if (_useGPS) {
        await context.read<PrayerProvider>().refreshWithAutoLocation();
      } else {
        await context.read<PrayerProvider>().refreshWithLocation(
          _cityController.text.trim(),
          _countryController.text.trim(),
        );
      }

      if (!mounted) return;

      final provider = context.read<PrayerProvider>();

      // Empty strings, not null: copyWith keeps the old value for null.
      final name = _nameController.text.trim();
      final updated = current.copyWith(
        name: name,
        displayName: name,
        city: provider.currentCity,
        country: provider.currentCountry,
        locationManualOverride: !_useGPS,
      );

      context.read<SettingsBloc>().add(SaveSettingsEvent(updated));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save location settings: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listener: (context, state) {
        if (!_initialized && state.settings != null) {
          final s = state.settings!;
          _nameController.text = s.name ?? '';
          _cityController.text = s.city;
          _countryController.text = s.country ?? '';
          setState(() => _initialized = true);
        }
        if (state.status == SettingsBlocStatus.success && _saving) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: AppColors.onPrimary,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text('Profile saved'),
                ],
              ),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          Navigator.of(context).pop();
        }
        if (state.status == SettingsBlocStatus.failure && _saving) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to save profile'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final settings = state.settings ?? SettingsEntity.empty();

        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'PROFILE',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            centerTitle: false,
          ),
          body: state.status == SettingsBlocStatus.loading && !_initialized
              ? Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenEdge,
                      vertical: AppSpacing.standard,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Avatar placeholder
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: AppColors.primary,
                                size: 40,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.standard),

                          // Info card
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.tight),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.secondary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppColors.primary,
                                  size: 16,
                                ),
                                const SizedBox(width: AppSpacing.tight),
                                Expanded(
                                  child: Text(
                                    'Changing your city will refresh prayer times.',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: AppColors.primary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.standard),

                          // Fields card
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.standard),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.outline.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildFieldLabel(
                                  context,
                                  'Display Name',
                                  'Optional — used in greeting',
                                ),
                                const SizedBox(height: AppSpacing.tight),
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    hintText: 'e.g. Abdullah',
                                    filled: true,
                                    fillColor: AppColors.surface,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.person_outline,
                                      color: AppColors.missedState,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.standard),
                                SwitchListTile(
                                  title: Text(
                                    'Use GPS / Auto-Detect',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Detect location automatically using GPS',
                                  ),
                                  value: _useGPS,
                                  activeColor: AppColors.primary,
                                  contentPadding: EdgeInsets.zero,
                                  onChanged: (val) {
                                    HapticsHelper.selectionClick();
                                    setState(() {
                                      _useGPS = val;
                                      if (val) {
                                        final provider = context
                                            .read<PrayerProvider>();
                                        _cityController.text =
                                            provider.currentCity;
                                        _countryController.text =
                                            provider.currentCountry;
                                      }
                                    });
                                  },
                                ),
                                const Divider(),
                                const SizedBox(height: AppSpacing.standard),
                                _buildFieldLabel(
                                  context,
                                  'City',
                                  'Required for prayer times',
                                ),
                                const SizedBox(height: AppSpacing.tight),
                                TextFormField(
                                  controller: _cityController,
                                  enabled: !_useGPS,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    hintText: 'e.g. Karachi, London',
                                    filled: true,
                                    fillColor: _useGPS
                                        ? AppColors.surfaceVariant
                                        : AppColors.surface,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.location_city_outlined,
                                      color: AppColors.missedState,
                                      size: 20,
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'City is required for prayer times';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.standard),
                                _buildFieldLabel(
                                  context,
                                  'Country',
                                  'Optional',
                                ),
                                const SizedBox(height: AppSpacing.tight),
                                TextFormField(
                                  controller: _countryController,
                                  enabled: !_useGPS,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    hintText: 'e.g. Pakistan, UK',
                                    filled: true,
                                    fillColor: _useGPS
                                        ? AppColors.surfaceVariant
                                        : AppColors.surface,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.flag_outlined,
                                      color: AppColors.missedState,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.section),

                          // Save button
                          ElevatedButton(
                            onPressed: _saving ? null : () => _save(settings),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.onPrimary,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _saving
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: AppColors.onPrimary,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Save Profile',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.standard),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildFieldLabel(BuildContext context, String label, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.missedState),
        ),
      ],
    );
  }
}
