/// The release of the Endurain server, as `GET /about` reports it.
///
/// Only `major.minor.patch` is kept: a pre-release (`v2027.1.0-beta1`) counts
/// as its release, since the beta serves the release's API.
class ServerVersion {
  const ServerVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// The oldest server this app works with. v2027.1 is the first with the data
  /// sources, the day lists and the import the Health tab uses.
  static const ServerVersion minimumSupported = ServerVersion(2027, 1, 0);

  static final RegExp _pattern = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)');

  /// Reads [value] (`v0.22.3`, `2027.1.0-beta1`), or returns `null` when it is
  /// not a version, including one with a part too large for an `int`.
  static ServerVersion? tryParse(Object? value) {
    if (value is! String) return null;
    final match = _pattern.firstMatch(value.trim());
    if (match == null) return null;
    final major = int.tryParse(match.group(1)!);
    final minor = int.tryParse(match.group(2)!);
    final patch = int.tryParse(match.group(3)!);
    if (major == null || minor == null || patch == null) return null;
    return ServerVersion(major, minor, patch);
  }

  /// Whether this app works with a server of this version.
  bool get isSupported => _compareTo(minimumSupported) >= 0;

  int _compareTo(ServerVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      other is ServerVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
