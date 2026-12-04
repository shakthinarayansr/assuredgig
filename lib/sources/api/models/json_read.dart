/// Reading JSON the server sent, without trusting its shape.
///
/// Two kinds of field, two policies:
///
///   * **Required** ([requireString], [requireInt], [requireDate]) throw
///     [FormatException]. A shift with no start time is not a shift with a
///     default start time — inventing `1970-01-01` would put a broken record
///     on screen as if it were real.
///   * **Optional** (`read…`) return null, or an empty list.
///
/// List endpoints parse item by item with [readItems], so one malformed row
/// costs that row — counted, never silently — rather than the whole screen.
library;

String requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('"$key" is missing or not a non-empty string');
}

String? readString(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.isNotEmpty ? value : null;
}

int requireInt(Map<String, dynamic> json, String key) =>
    readInt(json, key) ??
    (throw FormatException('"$key" is missing or not a number'));

/// Accepts `750` and `750.0`; money arrives in paise and is always whole.
int? readInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is num ? value.toInt() : null;
}

double? readDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is num ? value.toDouble() : null;
}

bool readBool(Map<String, dynamic> json, String key, {bool orElse = false}) =>
    readOptionalBool(json, key) ?? orElse;

/// Null when absent or not a boolean — for flags whose default is documented
/// elsewhere, so "not sent" and "false" stay distinguishable.
bool? readOptionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is bool ? value : null;
}

/// ISO-8601 with an offset, returned in the device's local zone for display.
/// The instant is the server's; only its presentation is local.
DateTime requireDate(Map<String, dynamic> json, String key) =>
    readDate(json, key) ??
    (throw FormatException('"$key" is missing or not an ISO-8601 date'));

DateTime? readDate(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) return null;
  return DateTime.tryParse(value)?.toLocal();
}

List<String> readStrings(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is List
      ? value.whereType<String>().toList(growable: false)
      : const <String>[];
}

Map<String, dynamic> readObject(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is Map<String, dynamic> ? value : const <String, dynamic>{};
}

/// The parsed items of a list field, and how many were dropped as malformed.
typedef ParsedItems<T> = ({List<T> items, int skipped});

ParsedItems<T> readItems<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Map<String, dynamic>) parse,
) {
  final value = json[key];
  if (value is! List) return (items: <T>[], skipped: 0);
  final items = <T>[];
  var skipped = 0;
  for (final raw in value) {
    try {
      if (raw is! Map<String, dynamic>) throw const FormatException('item');
      items.add(parse(raw));
    } on FormatException {
      skipped++;
    }
  }
  return (items: List<T>.unmodifiable(items), skipped: skipped);
}
