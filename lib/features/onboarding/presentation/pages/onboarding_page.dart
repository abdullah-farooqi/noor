import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/theme/animation_extensions.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/onboarding/presentation/bloc/onboarding_bloc.dart';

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

  // Temporary selected settings
  String _selectedMadhab = 'HANAFI';
  int _selectedCalculationMethod = 1;
  int _selectedDailyGoal = 1;
  OnboardingAwayDuration _selectedAwayDuration = OnboardingAwayDuration.skip;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _nextPage(OnboardingState state) {
    if (state.currentPageIndex == 1) {
      if (!_formKeyProfile.currentState!.validate()) return;
      context.read<OnboardingBloc>().add(
        OnboardingUpdateProfile(
          name: _nameController.text,
          city: _cityController.text,
          country: _countryController.text,
        ),
      );
    } else if (state.currentPageIndex == 2) {
      context.read<OnboardingBloc>().add(
        OnboardingUpdatePreferences(
          madhab: _selectedMadhab,
          calculationMethod: _selectedCalculationMethod,
          dailyQazaGoal: _selectedDailyGoal,
        ),
      );
    }

    HapticsHelper.lightImpact();
    context.read<OnboardingBloc>().add(OnboardingNextPage());
    _pageController.animateToPage(
      state.currentPageIndex + 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _prevPage(OnboardingState state) {
    HapticsHelper.lightImpact();
    context.read<OnboardingBloc>().add(OnboardingPrevPage());
    _pageController.animateToPage(
      state.currentPageIndex - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _submit() {
    HapticsHelper.mediumImpact();
    context.read<OnboardingBloc>().add(
      OnboardingUpdateNotificationSettings(
        notificationsEnabled: true,
        awayDuration: _selectedAwayDuration,
      ),
    );
    context.read<OnboardingBloc>().add(OnboardingSubmit());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        if (state.status == OnboardingStatus.success) {
          context.go('/dashboard');
        } else if (state.status == OnboardingStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'An error occurred'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: state.currentPageIndex > 0
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.primary,
                    ),
                    onPressed: () => _prevPage(state),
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
                // Linear Progress Indicator for pages
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenEdge,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (state.currentPageIndex + 1) / 4.0,
                      backgroundColor: AppColors.surfaceVariant,
                      valueColor: const AlwaysStoppedAnimation<Color>(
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
                      _buildProfileStep(state),
                      _buildPreferencesStep(state),
                      _buildSeedStep(state),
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
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'نُور',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 80,
              color: AppColors.primary,
              height: 1.2,
            ),
          ).withStagger(context, 0),
          const SizedBox(height: AppSpacing.tight),
          Text(
            'Welcome to Nūr',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ).withStagger(context, 1),
          const SizedBox(height: AppSpacing.standard),
          Text(
            "It's okay if you've missed prayers.\nMany Muslims feel this way.\nYou're not broken.",
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.missedState),
            textAlign: TextAlign.center,
          ).withStagger(context, 2),
          const SizedBox(height: AppSpacing.heroBreath),
          BreathingCard(
            child: ElevatedButton(
              onPressed: () => _nextPage(state),
              child: const Text('Begin →'),
            ),
          ).withStagger(context, 3),
        ],
      ),
    );
  }

  Widget _buildProfileStep(OnboardingState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Form(
        key: _formKeyProfile,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.standard),
            Text(
              'Tell us about yourself',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            const Text(
              'Your location is used to calculate exact prayer times locally on your device.',
              style: TextStyle(color: AppColors.missedState),
            ),
            const SizedBox(height: AppSpacing.major),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name (Optional)',
                hintText: 'Enter your name',
              ),
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: AppSpacing.standard),
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'City',
                hintText: 'e.g. Karachi, London, New York',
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
                hintText: 'e.g. Pakistan, United Kingdom',
              ),
            ),
            const SizedBox(height: AppSpacing.heroBreath),
            ElevatedButton(
              onPressed: () => _nextPage(state),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesStep(OnboardingState state) {
    final calcMethods = {
      1: 'University of Islamic Sciences, Karachi',
      2: 'Islamic Society of North America (ISNA)',
      3: 'Muslim World League (MWL)',
      4: 'Umm Al-Qura University, Makkah',
      5: 'Egyptian General Authority of Survey',
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.standard),
          Text(
            'Prayer Settings',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          const Text(
            'Choose your preferred calculation methods.',
            style: TextStyle(color: AppColors.missedState),
          ),
          const SizedBox(height: AppSpacing.major),
          DropdownButtonFormField<String>(
            value: _selectedMadhab,
            decoration: const InputDecoration(labelText: 'Madhab (Asr School)'),
            items: const [
              DropdownMenuItem(
                value: 'HANAFI',
                child: Text('Hanafi (Later Asr)'),
              ),
              DropdownMenuItem(
                value: 'SHAFI',
                child: Text('Shafi / Maliki / Hanbali (Earlier Asr)'),
              ),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedMadhab = val);
              }
            },
          ),
          const SizedBox(height: AppSpacing.standard),
          DropdownButtonFormField<int>(
            value: _selectedCalculationMethod,
            decoration: const InputDecoration(labelText: 'Calculation Method'),
            isExpanded: true,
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
          const SizedBox(height: AppSpacing.standard),
          const Text(
            'Daily Qaza Goal',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            'How many make-up prayers do you want to aim to recover each day? (Range: 1-5)',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.missedState),
          ),
          Slider(
            value: _selectedDailyGoal.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: '$_selectedDailyGoal prayer(s)',
            activeColor: AppColors.primary,
            inactiveColor: AppColors.surfaceVariant,
            onChanged: (val) {
              HapticsHelper.selectionClick();
              setState(() => _selectedDailyGoal = val.round());
            },
          ),
          Center(
            child: Text(
              '$_selectedDailyGoal prayer(s) per day',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.major),
          ElevatedButton(
            onPressed: () => _nextPage(state),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildSeedStep(OnboardingState state) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.standard),
          Text(
            'Starting Point',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          const Text(
            'Roughly how long have you been away from regular prayer? We use this to initialize a supportive recovery queue for you.',
            style: TextStyle(color: AppColors.missedState),
          ),
          const SizedBox(height: AppSpacing.major),
          Expanded(
            child: ListView(
              children: [
                _buildAwayOptionCard(
                  title: 'A few weeks',
                  subtitle:
                      'Seed a gentle starting point (~15 prayers to recover)',
                  option: OnboardingAwayDuration.fewWeeks,
                ),
                const SizedBox(height: AppSpacing.tight),
                _buildAwayOptionCard(
                  title: 'A few months',
                  subtitle:
                      'Seed a progressive starting point (~60 prayers to recover)',
                  option: OnboardingAwayDuration.fewMonths,
                ),
                const SizedBox(height: AppSpacing.tight),
                _buildAwayOptionCard(
                  title: 'A year or more',
                  subtitle:
                      'Seed a symbolic beginning (~100 prayers, no pressure)',
                  option: OnboardingAwayDuration.yearOrMore,
                ),
                const SizedBox(height: AppSpacing.tight),
                _buildAwayOptionCard(
                  title: 'Start fresh',
                  subtitle: 'Start with an empty queue, populate as you need',
                  option: OnboardingAwayDuration.skip,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.standard),
          if (state.status == OnboardingStatus.loading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          else
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Finish and Begin'),
            ),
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
            borderRadius: BorderRadius.circular(16),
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
                            : AppColors.onSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: isSelected
                            ? AppColors.onPrimary.withValues(alpha: 0.8)
                            : AppColors.missedState,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.onPrimary,
                  size: 24,
                )
              else
                const Icon(
                  Icons.circle_outlined,
                  color: AppColors.outline,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
