import 'dart:async';
import 'package:noor/features/prayer_gate/domain/services/prayer_gate_alarm_scheduler.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:noor/core/di/injection.dart';
import 'package:noor/core/platform/prayer_gate_platform.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/haptics_helper.dart';
import 'package:noor/features/prayer_gate/domain/entities/app_info.dart';
import 'package:noor/features/prayer_gate/domain/utils/blocked_apps_codec.dart';
import 'package:noor/features/settings/domain/repositories/settings_repository.dart';

class BlockedAppsPage extends StatefulWidget {
  const BlockedAppsPage({super.key});

  @override
  State<BlockedAppsPage> createState() => _BlockedAppsPageState();
}

class _BlockedAppsPageState extends State<BlockedAppsPage> {
  final PrayerGatePlatform _platform = getIt<PrayerGatePlatform>();
  final SettingsRepository _settingsRepository = getIt<SettingsRepository>();

  List<AppInfo> _allApps = const [];
  List<AppInfo> _filteredApps = const [];
  Set<String> _blocked = {};
  bool _loading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final settingsResult = await _settingsRepository.getSettings();
    final blocked = settingsResult.fold(
      (_) => <String>{},
      (settings) =>
          parseBlockedAppPackages(settings.blockedAppPackagesJson).toSet(),
    );

    if (!Platform.isAndroid) {
      setState(() {
        _loading = false;
        _blocked = blocked;
        _allApps = const [];
        _filteredApps = const [];
      });
      return;
    }

    final apps = await _platform.getInstalledApps();
    setState(() {
      _loading = false;
      _blocked = blocked;
      _allApps = apps
          .map(
            (app) => app.copyWith(isBlocked: blocked.contains(app.packageName)),
          )
          .toList();
      _filterApps(_searchController.text);
    });
  }

  void _filterApps(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredApps = _allApps;
      } else {
        _filteredApps = _allApps
            .where(
              (app) =>
                  app.displayName.toLowerCase().contains(query.toLowerCase()) ||
                  app.packageName.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  Future<void> _toggleApp(AppInfo app, bool blocked) async {
    HapticsHelper.selectionClick();
    final updated = Set<String>.from(_blocked);
    if (blocked) {
      updated.add(app.packageName);
    } else {
      updated.remove(app.packageName);
    }

    setState(() {
      _blocked = updated;
      _allApps = _allApps
          .map(
            (entry) => entry.packageName == app.packageName
                ? entry.copyWith(isBlocked: blocked)
                : entry,
          )
          .toList();
      _filterApps(_searchController.text);
    });

    final settingsResult = await _settingsRepository.getSettings();
    await settingsResult.fold(
      (failure) async {
        setState(() => _error = failure.toString());
      },
      (settings) async {
        final saveResult = await _settingsRepository.saveSettings(
          settings.copyWith(
            blockedAppPackagesJson: encodeBlockedAppPackages(
              updated.toList()..sort(),
            ),
          ),
        );
        saveResult.fold(
          (failure) => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save your choice.')),
          ),
          (_) => unawaited(
            getIt<PrayerGateAlarmScheduler>().scheduleUpcomingWindows(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Blocked during prayer'),
        elevation: 0,
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (!Platform.isAndroid) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.screenEdge),
          child: Text(
            'Blocking other apps is available on Android only.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.missedState),
          ),
        ),
      );
    }

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_allApps.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: Text(
            _error ?? 'No launchable apps found on this device.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.missedState),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenEdge,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _filterApps,
            decoration: InputDecoration(
              hintText: 'Search apps...',
              prefixIcon: Icon(Icons.search, color: AppColors.primary),
              filled: true,
              fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.tight),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenEdge,
          ),
          child: Text(
            'Choose apps that should pause with a prayer reminder during an open prayer window.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.missedState),
          ),
        ),
        const SizedBox(height: AppSpacing.tight),
        Expanded(
          child: _filteredApps.isEmpty
              ? const Center(child: Text('No apps match your search.'))
              : ListView.builder(
                  itemCount: _filteredApps.length,
                  padding: const EdgeInsets.only(bottom: AppSpacing.major),
                  itemBuilder: (context, index) {
                    final app = _filteredApps[index];
                    return CheckboxListTile(
                      key: ValueKey(app.packageName),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenEdge,
                        vertical: 4,
                      ),
                      secondary: app.icon != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                app.icon!,
                                width: 40,
                                height: 40,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.android, size: 40),
                              ),
                            )
                          : Icon(
                              Icons.android,
                              size: 40,
                              color: AppColors.outline,
                            ),
                      title: Text(
                        app.displayName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        app.packageName,
                        style: TextStyle(
                          color: AppColors.missedState,
                          fontSize: 11,
                        ),
                      ),
                      value: app.isBlocked,
                      activeColor: AppColors.primary,
                      onChanged: (checked) {
                        _toggleApp(app, checked ?? false);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
