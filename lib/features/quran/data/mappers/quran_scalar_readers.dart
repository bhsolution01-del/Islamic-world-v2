import '../../domain/quran_errors.dart';

/// Typed scalar readers shared by the Quran JSON mappers.
///
/// Required fields throw [MalformedQuranDataException] naming the exact field
/// and expected type; integral doubles (`7.0`) decode as ints so formatting
/// differences do not become failures. Optional numeric fields tolerate
/// absence instead, so dataset revisions stay forward-compatible.
int requireQuranInt(
  Map<String, dynamic> json,
  String field,
  String Function(String) where,
  String path,
) {
  final dynamic value = json[field];
  if (value is int) {
    return value;
  }
  if (value is double && value == value.truncateToDouble()) {
    return value.toInt();
  }
  throw MalformedQuranDataException(
    what: where(field),
    path: path,
    cause: 'expected an integer, got ${value.runtimeType}',
  );
}

double requireQuranDouble(
  Map<String, dynamic> json,
  String field,
  String Function(String) where,
  String path,
) {
  final dynamic value = json[field];
  if (value is double) {
    return value;
  }
  if (value is int) {
    return value.toDouble();
  }
  throw MalformedQuranDataException(
    what: where(field),
    path: path,
    cause: 'expected a number, got ${value.runtimeType}',
  );
}

String requireQuranString(
  Map<String, dynamic> json,
  String field,
  String Function(String) where,
  String path,
) {
  final dynamic value = json[field];
  if (value is String) {
    return value;
  }
  throw MalformedQuranDataException(
    what: where(field),
    path: path,
    cause: 'expected a string, got ${value.runtimeType}',
  );
}


double? optionalQuranDouble(Map<String, dynamic> json, String field) {
  final dynamic value = json[field];
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return null;
}

int? optionalQuranInt(Map<String, dynamic> json, String field) {
  final dynamic value = json[field];
  if (value == null) return null;
  if (value is int) return value;
  if (value is double && value == value.truncateToDouble()) {
    return value.toInt();
  }
  return null;
}
