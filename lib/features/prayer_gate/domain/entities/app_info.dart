import 'dart:typed_data';

class AppInfo {
  final String packageName;
  final String displayName;
  final Uint8List? icon;
  final bool isBlocked;

  const AppInfo({
    required this.packageName,
    required this.displayName,
    this.icon,
    this.isBlocked = false,
  });

  AppInfo copyWith({
    String? packageName,
    String? displayName,
    Uint8List? icon,
    bool? isBlocked,
  }) {
    return AppInfo(
      packageName: packageName ?? this.packageName,
      displayName: displayName ?? this.displayName,
      icon: icon ?? this.icon,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
