/// Something the user logged, which they can change or delete.
abstract interface class HealthEntry {
  String get id;

  /// Counts the changes. The server refuses a change of an older version than
  /// it has.
  int get version;
}
