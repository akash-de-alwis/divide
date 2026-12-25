/// Turns "1.2.3" or "v1.2.3" into Android's build number, 10203.
/// Returns null when [text] is not a version this app could have.
int? buildNumber(String text) {
  final match = RegExp(r'^v?(\d+)\.(\d{1,2})\.(\d{1,2})$').firstMatch(text);
  if (match == null) return null;
  final [major, minor, patch] = [
    for (var i = 1; i <= 3; i++) int.parse(match.group(i)!),
  ];
  return major * 10000 + minor * 100 + patch;
}
