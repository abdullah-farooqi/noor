import 'package:noor/features/auth/presentation/bloc/auth_state.dart';
import 'package:noor/features/settings/domain/entities/settings_entity.dart';

/// Resolves user-facing profile labels from local settings + auth state.
class UserProfileHelper {
  UserProfileHelper._();

  static String displayName(SettingsEntity settings, AuthState authState) {
    if (settings.displayName?.trim().isNotEmpty == true) {
      return settings.displayName!.trim();
    }
    if (settings.name?.trim().isNotEmpty == true) {
      return settings.name!.trim();
    }
    final email = accountEmail(settings, authState);
    if (email != null) {
      return email.split('@').first;
    }
    if (authState is AuthGuest) return 'Guest';
    return 'Your Profile';
  }

  static String? accountEmail(SettingsEntity settings, AuthState authState) {
    if (authState is AuthAuthenticated &&
        authState.user.email?.isNotEmpty == true) {
      return authState.user.email;
    }
    if (settings.email?.trim().isNotEmpty == true) {
      return settings.email!.trim();
    }
    return null;
  }

  static String subtitle(SettingsEntity settings, AuthState authState) {
    final locationParts = <String>[];
    if (settings.city.trim().isNotEmpty) {
      locationParts.add(settings.city.trim());
    }
    if (settings.country?.trim().isNotEmpty == true) {
      locationParts.add(settings.country!.trim());
    }
    if (locationParts.isNotEmpty) {
      return locationParts.join(', ');
    }

    final email = accountEmail(settings, authState);
    if (email != null) return email;

    if (authState is AuthGuest) {
      return 'Browsing locally on this device';
    }
    return 'Tap to set your name and location';
  }

  static String accountStatusLabel(AuthState authState) {
    return switch (authState) {
      AuthGuest() => 'Guest account',
      AuthAuthenticated() => 'Signed in',
      AuthLoading() => 'Updating account…',
      _ => '',
    };
  }
}
