import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:noor/core/platform/battery_optimization_helper.dart';
import 'package:noor/core/platform/prayer_gate_platform.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/theme/animation_extensions.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:noor/core/providers/prayer_provider.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  final _formKeyProfile = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  String _selectedMadhab = 'HANAFI';
  int _selectedCalculationMethod = 1;
  int _selectedDailyGoal = 1;
  OnboardingAwayDuration _selectedAwayDuration = OnboardingAwayDuration.skip;

  bool _graceModeEnabled = true;
  bool _hasExistingQaza = false;
  bool _enableQazaReminders = true;
  final bool _notificationsEnabled = true;
  bool _prayerGateEnabled = false;
  bool _systemOverlayEnabled = false;
  bool _requestedLocationPermission = false;

  int _currentHadithIndex = 0;
  Timer? _hadithTimer;
  final List<String> _hadiths = [
    '"The most beloved of deeds to Allah is that which is consistent, even if it is small."\n— Prophet Muhammad ﷺ',
    '"Establish prayer, for indeed, prayer prohibits immorality and wrongdoing."\n— Quran 29:45',
    '"Know that the best of your deeds is the prayer."\n— Prophet Muhammad ﷺ',
    '"For indeed, with hardship [will be] ease."\n— Quran 94:5',
    '"My Mercy encompasses all things."\n— Quran 7:156',
  ];

  @override
  void initState() {
    super.initState();
    _hadithTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      // Only the building page shows these; reduced motion keeps the first.
      final onBuildingPage =
          mounted && context.read<OnboardingBloc>().state.currentPageIndex == 5;
      if (onBuildingPage && !MediaQuery.of(context).disableAnimations) {
        setState(() {
          _currentHadithIndex = (_currentHadithIndex + 1) % _hadiths.length;
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PrayerProvider>();

      if (provider.currentCity.isNotEmpty) {
        _cityController.text = provider.currentCity;
      }
      if (provider.currentCountry.isNotEmpty) {
        _countryController.text = provider.currentCountry;
      }

      provider.addListener(_onPrayerProviderChanged);
    });
  }

  /// An explicit tap replaces whatever is in the fields.
  Future<void> _detectLocation() async {
    final provider = context.read<PrayerProvider>();
    await provider.refreshWithAutoLocation();
    if (!mounted) return;
    if (provider.currentCity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not find your location. Type your city.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _cityController.text = provider.currentCity;
    _countryController.text = provider.currentCountry;
  }

  void _onPrayerProviderChanged() {
    if (!mounted) return;
    final provider = context.read<PrayerProvider>();
    if (_cityController.text.isEmpty && provider.currentCity.isNotEmpty) {
      _cityController.text = provider.currentCity;
    }
    if (_countryController.text.isEmpty && provider.currentCountry.isNotEmpty) {
      _countryController.text = provider.currentCountry;
    }
  }

  @override
  void dispose() {
    _hadithTimer?.cancel();
    try {
      context.read<PrayerProvider>().removeListener(_onPrayerProviderChanged);
    } catch (_) {}
    _pageController.dispose();
    _nameController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _nextPage(OnboardingState state) {
    HapticsHelper.lightImpact();
    final nextIndex = state.currentPageIndex + 1;
    context.read<OnboardingBloc>().add(OnboardingNextPage());
    _pageController.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _handleNextStep(OnboardingState state) {
    HapticsHelper.lightImpact();
    if (state.currentPageIndex == 0) {
      context.read<OnboardingBloc>().add(
        OnboardingUpdateQ1Name(_nameController.text),
      );
      _nextPage(state);
    } else if (state.currentPageIndex == 1) {
      if (!_formKeyProfile.currentState!.validate()) {
        HapticsHelper.errorImpact();
        return;
      }
      context.read<OnboardingBloc>().add(
        OnboardingUpdateQ2Location(
          city: _cityController.text.trim(),
          country: _countryController.text.trim(),
          calculationMethod: _selectedCalculationMethod,
          // A typed city must not be replaced by GPS on the next launch.
          manualLocation:
              _cityController.text.trim() !=
              context.read<PrayerProvider>().currentCity,
        ),
      );
      _nextPage(state);
    } else if (state.currentPageIndex == 2) {
      context.read<OnboardingBloc>().add(
        OnboardingUpdateQ3PrayerStyle(
          madhab: _selectedMadhab,
          graceModeEnabled: _graceModeEnabled,
        ),
      );
      _nextPage(state);
    } else if (state.currentPageIndex == 3) {
      context.read<OnboardingBloc>().add(
        OnboardingUpdateQ4QazaGoal(
          hasExistingQaza: _hasExistingQaza,
          dailyQazaGoal: _hasExistingQaza ? _selectedDailyGoal : 0,
          awayDuration: _hasExistingQaza
              ? _selectedAwayDuration
              : OnboardingAwayDuration.skip,
        ),
      );
      _nextPage(state);
    } else if (state.currentPageIndex == 4) {
      context.read<OnboardingBloc>().add(
        OnboardingUpdateQ5Notifications(
          enableQazaReminders: _enableQazaReminders,
          notificationsEnabled: _notificationsEnabled,
          prayerGateEnabled: _prayerGateEnabled,
          systemOverlayEnabled: _systemOverlayEnabled,
        ),
      );

      _nextPage(state);
      context.read<OnboardingBloc>().add(OnboardingSubmit());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        if (state.status == OnboardingStatus.success) {
          HapticsHelper.mediumImpact();
          _pageController.animateToPage(
            6,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        } else if (state.status == OnboardingStatus.failure) {
          HapticsHelper.errorImpact();
          _pageController.animateToPage(
            4,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'An error occurred'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        if (state.currentPageIndex == 1 && !_requestedLocationPermission) {
          _requestedLocationPermission = true;
          context.read<PrayerProvider>().refreshWithAutoLocation();
        }
      },
      builder: (context, state) {
        final showProgress = state.currentPageIndex < 5;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: state.currentPageIndex > 0 && state.currentPageIndex < 5
                ? IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      HapticsHelper.lightImpact();
                      context.read<OnboardingBloc>().add(
                        OnboardingPreviousPage(),
                      );
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                  )
                : null,
            title: Text(
              'NŪR',
              style: TextStyle(
                fontFamily: 'Rubik',
                fontWeight: FontWeight.w500,
                fontSize: 20,
                letterSpacing: 2,
                color: AppColors.primary,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (showProgress)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenEdge,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (state.currentPageIndex + 1) / 5.0,
                        backgroundColor: AppColors.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildWelcomeStep(state),
                      _buildLocationAndMethodStep(state),
                      _buildPrayerStyleStep(state),
                      _buildQazaRecoveryStep(state),
                      _buildNotificationsStep(state),
                      _buildPlanGenerationStep(state),
                      _buildOnboardingCompleteStep(state),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeStep(OnboardingState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.08),
          const Text(
            'نُور',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 64,
              color: AppColors.secondary,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            'Welcome to Nūr',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.standard),

          Container(
            padding: const EdgeInsets.all(AppSpacing.standard),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: AppShapes.card.borderRadius,
              border: Border.all(
                color: AppColors.outline.withValues(alpha: 0.3),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: Text(
                _hadiths[_currentHadithIndex],
                key: ValueKey<int>(_currentHadithIndex),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.section),

          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'What should we call you? (Optional)',
              hintText: 'Enter your name',
            ),
            keyboardType: TextInputType.name,
          ),

          const SizedBox(height: AppSpacing.section),

          ElevatedButton(
            onPressed: () => _handleNextStep(state),
            child: const Text('Begin Setup →'),
          ),
          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }

  Widget _buildLocationAndMethodStep(OnboardingState state) {
    final calcMethods = {
      1: 'University of Islamic Sciences, Karachi',
      2: 'Islamic Society of North America (ISNA)',
      3: 'Muslim World League (MWL)',
      4: 'Umm Al-Qura University, Makkah',
      5: 'Egyptian General Authority of Survey',
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Form(
        key: _formKeyProfile,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Location & Calculation Method',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Text(
              'Your location is used to calculate exact prayer times locally on your device.',
              style: TextStyle(color: AppColors.missedState),
            ),
            const SizedBox(height: AppSpacing.section),

            OutlinedButton(
              onPressed: () {
                HapticsHelper.lightImpact();
                _detectLocation();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.my_location, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.tight),
                  Flexible(
                    child: Text(
                      'Detect My Location Automatically',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.section),

            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'City',
                hintText: 'e.g. London, Karachi, New York',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'City is required to calculate prayer times';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.standard),
            TextFormField(
              controller: _countryController,
              decoration: const InputDecoration(
                labelText: 'Country (Optional)',
                hintText: 'e.g. United Kingdom, Pakistan',
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            DropdownButtonFormField<int>(
              value: _selectedCalculationMethod,
              decoration: const InputDecoration(
                labelText: 'Calculation Method',
              ),
              isExpanded: true,
              dropdownColor: AppColors.surface,
              items: calcMethods.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedCalculationMethod = val);
                }
              },
            ),
            const SizedBox(height: AppSpacing.major),
            ElevatedButton(
              onPressed: () => _handleNextStep(state),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerStyleStep(OnboardingState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Prayer Style & Comfort',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            'Choose your preferred Islamic school of thought and prayer tracking settings.',
            style: TextStyle(color: AppColors.missedState),
          ),
          const SizedBox(height: AppSpacing.section),

          Text(
            'Asr Calculation Method (Madhab)',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Row(
            children: [
              Expanded(
                child: _buildSelectionCard(
                  title: 'Hanafi\n(Later Asr)',
                  isSelected: _selectedMadhab == 'HANAFI',
                  onTap: () => setState(() => _selectedMadhab = 'HANAFI'),
                ),
              ),
              const SizedBox(width: AppSpacing.standard),
              Expanded(
                child: _buildSelectionCard(
                  title: 'Shafi / Maliki / Hanbali\n(Earlier Asr)',
                  isSelected: _selectedMadhab == 'SHAFI',
                  onTap: () => setState(() => _selectedMadhab = 'SHAFI'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.section),

          Container(
            padding: const EdgeInsets.all(AppSpacing.standard),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: AppShapes.card.borderRadius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Grace Mode',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Switch(
                      value: _graceModeEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        HapticsHelper.selectionClick();
                        setState(() => _graceModeEnabled = val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.tight),
                Text(
                  'Grace Mode gives you until the next day to mark today\'s prayers, helping you log your prayer life with compassion and peace of mind.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.missedState,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.major),
          ElevatedButton(
            onPressed: () => _handleNextStep(state),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCard({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () {
          HapticsHelper.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? AppColors.onPrimary : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQazaRecoveryStep(OnboardingState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Qaza Recovery & History',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            'Nūr helps you recover missed prayers gracefully and shame-free. Do you have any missed prayers you wish to log?',
            style: TextStyle(color: AppColors.missedState),
          ),
          const SizedBox(height: AppSpacing.section),

          _buildRadioOptionCard(
            title: 'Yes, I have missed prayers to make up',
            subtitle: 'We will set up a gentle daily recovery queue for you.',
            isSelected: _hasExistingQaza,
            onTap: () => setState(() => _hasExistingQaza = true),
          ),
          const SizedBox(height: AppSpacing.standard),
          _buildRadioOptionCard(
            title: 'No, I am starting fresh',
            subtitle:
                'Start with an empty queue, and only log prayers from today onward.',
            isSelected: !_hasExistingQaza,
            onTap: () => setState(() {
              _hasExistingQaza = false;
              _selectedDailyGoal = 0;
            }),
          ),
          const SizedBox(height: AppSpacing.section),

          if (_hasExistingQaza) ...[
            Text(
              'Select a Daily Recovery Goal',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppSpacing.tight;
                final itemSize = ((constraints.maxWidth - gap * 5) / 6).clamp(
                  48.0,
                  56.0,
                );
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: gap,
                  runSpacing: gap,
                  children: List.generate(6, (index) {
                    final isSelected = _selectedDailyGoal == index;
                    return Semantics(
                      button: true,
                      selected: isSelected,
                      child: GestureDetector(
                        onTap: () {
                          HapticsHelper.selectionClick();
                          setState(() => _selectedDailyGoal = index);
                        },
                        child: Container(
                          width: itemSize,
                          height: itemSize,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            '$index',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? AppColors.onPrimary
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
            const SizedBox(height: AppSpacing.section),

            Text(
              'How long have you been away? (Optional setup)',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            _buildAwayOptionCard(
              title: 'A few weeks',
              subtitle: 'Adds 3 days of missed prayers',
              option: OnboardingAwayDuration.fewWeeks,
            ),
            const SizedBox(height: AppSpacing.tight),
            _buildAwayOptionCard(
              title: 'A few months',
              subtitle: 'Adds 12 days of missed prayers',
              option: OnboardingAwayDuration.fewMonths,
            ),
            const SizedBox(height: AppSpacing.tight),
            _buildAwayOptionCard(
              title: 'A year or more',
              subtitle: 'Adds 20 days of missed prayers',
              option: OnboardingAwayDuration.yearOrMore,
            ),
            const SizedBox(height: AppSpacing.tight),
            _buildAwayOptionCard(
              title: 'Skip / Set up later',
              subtitle: 'No initial queue, populate qaza manually',
              option: OnboardingAwayDuration.skip,
            ),
          ],
          const SizedBox(height: AppSpacing.major),
          ElevatedButton(
            onPressed: () => _handleNextStep(state),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOptionCard({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () {
          HapticsHelper.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.standard),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.surfaceVariant,
            borderRadius: AppShapes.card.borderRadius,
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.missedState,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsStep(OnboardingState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Gentle Notifications',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            'Remind yourself of your salah values gently. You can adjust alert configurations anytime in Settings.',
            style: TextStyle(color: AppColors.missedState),
          ),
          const SizedBox(height: AppSpacing.section),

          _buildSwitchTile(
            title: 'Enable Qaza Reminders',
            subtitle: 'A daily reminder for your recovery prayers',
            value: _enableQazaReminders,
            onChanged: (val) {
              setState(() {
                _enableQazaReminders = val;
              });
            },
          ),

          Divider(color: AppColors.outline, height: 1),
          _buildSwitchTile(
            title: 'Prayer Gate',
            subtitle:
                'Show a gentle in-app reminder during open prayer windows.',
            value: _prayerGateEnabled,
            onChanged: (val) {
              setState(() {
                _prayerGateEnabled = val;
                if (!val) _systemOverlayEnabled = false;
              });
            },
          ),

          if (Platform.isAndroid && _prayerGateEnabled) ...[
            const SizedBox(height: AppSpacing.standard),
            Container(
              padding: const EdgeInsets.all(AppSpacing.standard),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.12),
                borderRadius: AppShapes.card.borderRadius,
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.layers_outlined,
                        color: AppColors.secondary,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Block other apps too',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  Text(
                    'On Android, Nūr can show a reminder over any app during prayer time. '
                    'This requires draw-over-apps and usage access permissions. '
                    'Then choose the apps in Settings, under Blocked apps.',
                    style: TextStyle(
                      color: AppColors.missedState,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.standard),
                  _buildSwitchTile(
                    title: 'Enable system overlay',
                    value: _systemOverlayEnabled,
                    onChanged: (val) async {
                      if (val) {
                        final platform = getIt<PrayerGatePlatform>();
                        await platform.requestOverlayPermission();
                        await platform.requestUsageStatsPermission();
                      }
                      setState(() => _systemOverlayEnabled = val);
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.micro),
          Text(
            'You can always change this in Settings.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.missedState, fontSize: 11),
          ),

          if (_enableQazaReminders && Platform.isAndroid) ...[
            const SizedBox(height: AppSpacing.section),
            Container(
              padding: const EdgeInsets.all(AppSpacing.standard),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.12),
                borderRadius: AppShapes.card.borderRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Android System Settings',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  Text(
                    'To ensure alerts trigger reliably without background delays, enable exact alarms and whitelist Nūr from battery optimization.',
                    style: TextStyle(
                      color: AppColors.missedState,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.standard),
                  OutlinedButton(
                    onPressed: () async {
                      HapticsHelper.lightImpact();
                      await BatteryOptimizationHelper.openBatteryOptimizationSettings();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: const Text('Configure System Settings'),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.section),
          ElevatedButton(
            onPressed: () => _handleNextStep(state),
            child: const Text('Finish and Build Plan'),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return SwitchListTile(
      contentPadding: contentPadding ?? EdgeInsets.zero,
      title: Text(
        title,
        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: TextStyle(color: AppColors.missedState))
          : null,
      value: value,
      activeColor: AppColors.primary,
      onChanged: (val) {
        HapticsHelper.selectionClick();
        onChanged(val);
      },
    );
  }

  Widget _buildPlanGenerationStep(OnboardingState state) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child:
                const Icon(
                      Icons.blur_circular,
                      size: 100,
                      color: AppColors.secondary,
                    )
                    .animate(
                      onPlay: (controller) {
                        if (!MediaQuery.of(context).disableAnimations) {
                          controller.repeat(reverse: true);
                        }
                      },
                    )
                    .scale(
                      begin: const Offset(1.0, 1.0),
                      end: const Offset(1.15, 1.15),
                      duration: 1000.ms,
                      curve: Curves.easeInOut,
                    )
                    .rotate(duration: 4000.ms),
          ),
          const SizedBox(height: AppSpacing.major),
          Text(
            'Building your plan...',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            'رَبِّ يَسِّرْ وَلَا تُعَسِّرْ\n(My Lord, make things easy, and do not make them difficult)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.arabicFontFamily,
              fontSize: 18,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboardingCompleteStep(OnboardingState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.08),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star,
                color: AppColors.secondary,
                size: 36,
              ).animate().scale(
                delay: 200.ms,
                duration: 400.ms,
                curve: Curves.elasticOut,
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.star,
                color: AppColors.secondary,
                size: 48,
              ).animate().scale(
                delay: 500.ms,
                duration: 400.ms,
                curve: Curves.elasticOut,
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.star,
                color: AppColors.secondary,
                size: 36,
              ).animate().scale(
                delay: 800.ms,
                duration: 400.ms,
                curve: Curves.elasticOut,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.major),
          Text(
            'Your prayer space is ready.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          Text(
            _hasExistingQaza
                ? 'May Allah bless your path to consistency. You\'ve set a recovery goal of $_selectedDailyGoal qaza prayer(s) daily.'
                : 'May Allah bless your path to consistency. You are starting with a clean slate!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.missedState, fontSize: 15),
          ),
          const SizedBox(height: AppSpacing.section),
          Text(
            'مَعَ السَّلَامَة\n(Go with safety and peace)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.arabicFontFamily,
              fontSize: 20,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: AppSpacing.section),
          ElevatedButton(
            onPressed: () {
              HapticsHelper.mediumImpact();
              context.go('/dashboard');
            },
            child: const Text('Let\'s begin →'),
          ),
          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }

  Widget _buildAwayOptionCard({
    required String title,
    required String subtitle,
    required OnboardingAwayDuration option,
  }) {
    final isSelected = _selectedAwayDuration == option;

    return PrayerCardPulse(
      selected: isSelected,
      child: Semantics(
        button: true,
        selected: isSelected,
        child: GestureDetector(
          onTap: () {
            HapticsHelper.selectionClick();
            setState(() => _selectedAwayDuration = option);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(AppSpacing.standard),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
              borderRadius: AppShapes.card.borderRadius,
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.outline.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Rubik',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppColors.onPrimary
                              : AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected
                              ? AppColors.onPrimary.withValues(alpha: 0.8)
                              : AppColors.missedState,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? AppColors.onPrimary : AppColors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
