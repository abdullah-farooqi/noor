import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/calendar/presentation/widgets/calendar_view.dart';
import 'package:noor/features/dashboard/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/settings/presentation/bloc/settings_bloc.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  Future<DateTime?> _dhuhrOn(DateTime day) async {
    final times = await getIt<PrayerTimesRepository>().getPrayerTimesForDay(
      day,
    );
    return times.toNullable()?.dhuhr;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            final settings = state.settings;
            if (settings == null) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            return CalendarView(
              settings: settings,
              today: DateUtils.dateOnly(DateTime.now()),
              dhuhrOn: _dhuhrOn,
              onSunnahsChanged: (done) =>
                  context.read<SettingsBloc>().add(SaveFridaySunnahs(done)),
              onOpenSettings: () => context.go('/settings'),
            );
          },
        ),
      ),
    );
  }
}
