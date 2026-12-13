import 'dart:convert';

List<String> parseBlockedAppPackages(String jsonValue) {
  try {
    final decoded = jsonDecode(jsonValue);
    if (decoded is! List) return const [];
    return decoded.whereType<String>().toList();
  } catch (_) {
    return const [];
  }
}

String encodeBlockedAppPackages(List<String> packages) {
  return jsonEncode(packages);
}
